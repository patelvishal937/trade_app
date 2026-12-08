import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/error/result.dart';
import '../data/drift_watchlist_repository.dart';
import '../domain/watchlist.dart';
import '../domain/watchlist_repository.dart';
import '../domain/watchlist_use_cases.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>(
  (ref) => DriftWatchlistRepository(ref.watch(databaseProvider)),
);

/// All watchlists, kept in step with the database, with optimistic updates
/// for drag reorder so a dropped row never jumps back while the write runs.
class WatchlistsController extends StreamNotifier<List<Watchlist>> {
  WatchlistRepository get _repository => ref.read(watchlistRepositoryProvider);

  @override
  Stream<List<Watchlist>> build() => ref.watch(watchlistRepositoryProvider).watchAll();

  Future<Result<Watchlist>> create(String name) => CreateWatchlist(_repository)(name);

  Future<Result<void>> rename(int id, String name) => RenameWatchlist(_repository)(id, name);

  Future<Result<void>> delete(int id) => _repository.delete(id);

  Future<Result<void>> addSymbol(int id, String symbol) => _repository.addSymbol(id, symbol);

  /// Optimistic: a swiped-away row must leave the list in the same frame.
  Future<Result<void>> removeSymbol(int id, String symbol) {
    _applyLocally(id, (symbols) => [...symbols]..remove(symbol));
    return _persist(_repository.removeSymbol(id, symbol));
  }

  /// Puts back a removed symbol at its old position (for Undo).
  Future<Result<void>> restoreSymbol(int id, String symbol, List<String> previousOrder) async {
    final added = await _repository.addSymbol(id, symbol);
    if (!added.isOk) return added;
    return _repository.reorder(id, previousOrder);
  }

  /// Optimistic: a dropped row stays where it was dropped while the write runs.
  Future<Result<void>> reorder(int id, List<String> orderedSymbols) {
    _applyLocally(id, (_) => orderedSymbols);
    return _persist(_repository.reorder(id, orderedSymbols));
  }

  void _applyLocally(int id, List<String> Function(List<String> symbols) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([
      for (final list in current)
        list.id == id ? Watchlist(id: id, name: list.name, symbols: change(list.symbols)) : list,
    ]);
  }

  /// On failure, reloads from the database so the screen shows what is saved.
  Future<Result<void>> _persist(Future<Result<void>> write) async {
    final result = await write;
    if (!result.isOk && ref.mounted) ref.invalidateSelf();
    return result;
  }
}

final watchlistsProvider = StreamNotifierProvider<WatchlistsController, List<Watchlist>>(WatchlistsController.new);

/// The watchlist whose chip is selected. `null` means "the first one".
class SelectedWatchlistNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? id) => state = id;
}

final selectedWatchlistIdProvider = NotifierProvider<SelectedWatchlistNotifier, int?>(SelectedWatchlistNotifier.new);
