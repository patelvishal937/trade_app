import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/guarded.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../market/data/stock_catalog.dart';
import '../domain/watchlist.dart';
import '../domain/watchlist_name.dart';
import '../domain/watchlist_repository.dart';

class DriftWatchlistRepository implements WatchlistRepository {
  DriftWatchlistRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  JoinedSelectStatement<HasResultSet, dynamic> get _listsWithItems {
    final lists = _db.watchlists;
    final items = _db.watchlistItems;
    return _db.select(lists).join([leftOuterJoin(items, items.watchlistId.equalsExp(lists.id))])
      ..orderBy([OrderingTerm.asc(lists.createdAt), OrderingTerm.asc(lists.id), OrderingTerm.asc(items.position)]);
  }

  @override
  Stream<List<Watchlist>> watchAll() => _listsWithItems.watch().map(_group);

  @override
  Future<List<Watchlist>> getAll() async => _group(await _listsWithItems.get());

  List<Watchlist> _group(List<TypedResult> rows) {
    final order = <int>[];
    final names = <int, String>{};
    final symbols = <int, List<String>>{};
    for (final row in rows) {
      final list = row.readTable(_db.watchlists);
      if (!names.containsKey(list.id)) {
        order.add(list.id);
        names[list.id] = list.name;
        symbols[list.id] = [];
      }
      final item = row.readTableOrNull(_db.watchlistItems);
      // Ignore symbols the app no longer knows, rather than crash on them.
      if (item != null && StockCatalog.contains(item.symbol)) symbols[list.id]!.add(item.symbol);
    }
    return [for (final id in order) Watchlist(id: id, name: names[id]!, symbols: symbols[id]!)];
  }

  @override
  Future<Result<Watchlist>> create(String name) => guarded(() async {
        final id = await _db.into(_db.watchlists).insert(
              WatchlistsCompanion.insert(name: name, nameKey: WatchlistName.keyOf(name), createdAt: _clock()),
            );
        return Watchlist(id: id, name: name, symbols: const []);
      });

  @override
  Future<Result<void>> rename(int id, String name) => guarded(() async {
        await (_db.update(_db.watchlists)..where((w) => w.id.equals(id)))
            .write(WatchlistsCompanion(name: Value(name), nameKey: Value(WatchlistName.keyOf(name))));
      });

  @override
  Future<Result<void>> delete(int id) => guarded(() async {
        await (_db.delete(_db.watchlists)..where((w) => w.id.equals(id))).go();
      });

  @override
  Future<Result<void>> addSymbol(int watchlistId, String symbol) async {
    if (!StockCatalog.contains(symbol)) return Err(ValidationFailure('Unknown symbol $symbol'));
    return guarded(() async {
      final items = _db.watchlistItems;
      final maxPosition = items.position.max();
      final last = await (_db.selectOnly(items)
            ..addColumns([maxPosition])
            ..where(items.watchlistId.equals(watchlistId)))
          .map((row) => row.read(maxPosition))
          .getSingle();
      await _db.into(items).insert(
            WatchlistItemsCompanion.insert(watchlistId: watchlistId, symbol: symbol, position: (last ?? -1) + 1),
            mode: InsertMode.insertOrIgnore,
          );
    });
  }

  @override
  Future<Result<void>> removeSymbol(int watchlistId, String symbol) => guarded(() async {
        await (_db.delete(_db.watchlistItems)
              ..where((i) => i.watchlistId.equals(watchlistId) & i.symbol.equals(symbol)))
            .go();
      });

  @override
  Future<Result<void>> reorder(int watchlistId, List<String> orderedSymbols) => guarded(() async {
        await _db.transaction(() async {
          for (var position = 0; position < orderedSymbols.length; position++) {
            await (_db.update(_db.watchlistItems)
                  ..where((i) => i.watchlistId.equals(watchlistId) & i.symbol.equals(orderedSymbols[position])))
                .write(WatchlistItemsCompanion(position: Value(position)));
          }
        });
      });
}
