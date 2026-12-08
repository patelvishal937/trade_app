import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/database/app_database.dart';
import 'package:trade_app/core/error/failure.dart';
import 'package:trade_app/features/watchlist/data/drift_watchlist_repository.dart';
import 'package:trade_app/features/watchlist/domain/watchlist_use_cases.dart';

import '../../support/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftWatchlistRepository repo;
  late CreateWatchlist create;
  late RenameWatchlist rename;

  setUp(() async {
    db = await openEmptyTestDatabase();
    repo = DriftWatchlistRepository(db);
    create = CreateWatchlist(repo);
    rename = RenameWatchlist(repo);
  });

  tearDown(() => db.close());

  test('a new database starts with the starter watchlist', () async {
    final seeded = DriftWatchlistRepository(openTestDatabase());
    final lists = await seeded.getAll();
    expect(lists.single.name, AppDatabase.starterWatchlistName);
    expect(lists.single.symbols, AppDatabase.starterSymbols);
  });

  test('creates watchlists and keeps symbols in insertion order', () async {
    final list = (await create('Banks')).valueOrNull!;
    await repo.addSymbol(list.id, 'HDFCBANK');
    await repo.addSymbol(list.id, 'SBIN');
    await repo.addSymbol(list.id, 'HDFCBANK'); // duplicate ignored

    final all = await repo.getAll();
    expect(all.single.name, 'Banks');
    expect(all.single.symbols, ['HDFCBANK', 'SBIN']);
  });

  test('reorder persists the new order', () async {
    final list = (await create('Tech')).valueOrNull!;
    for (final s in ['TCS', 'INFY', 'BHARTIARTL']) {
      await repo.addSymbol(list.id, s);
    }
    await repo.reorder(list.id, ['BHARTIARTL', 'TCS', 'INFY']);

    expect((await repo.getAll()).single.symbols, ['BHARTIARTL', 'TCS', 'INFY']);
  });

  test('removed symbols are gone', () async {
    final list = (await create('Mixed')).valueOrNull!;
    await repo.addSymbol(list.id, 'ITC');
    await repo.addSymbol(list.id, 'LT');
    await repo.removeSymbol(list.id, 'ITC');

    expect((await repo.getAll()).single.symbols, ['LT']);
  });

  test('deleting a watchlist deletes its items', () async {
    final list = (await create('Temp')).valueOrNull!;
    await repo.addSymbol(list.id, 'TCS');
    await repo.delete(list.id);

    expect(await repo.getAll(), isEmpty);
    expect(await db.select(db.watchlistItems).get(), isEmpty);
  });

  test('names must be non-empty and unique ignoring case', () async {
    await create('Banks');

    expect((await create('   ')).failureOrNull, isA<ValidationFailure>());
    expect((await create('banks')).failureOrNull, isA<ValidationFailure>());
    expect((await create('x' * 31)).failureOrNull, isA<ValidationFailure>());
  });

  test('rename validates against other lists but allows a case change', () async {
    final banks = (await create('Banks')).valueOrNull!;
    await create('Tech');

    expect((await rename(banks.id, 'tech')).failureOrNull, isA<ValidationFailure>());
    expect((await rename(banks.id, 'BANKS')).isOk, isTrue);
    expect((await repo.getAll()).first.name, 'BANKS');
  });

  test('unknown symbols are rejected', () async {
    final list = (await create('Any')).valueOrNull!;
    expect((await repo.addSymbol(list.id, 'NOPE')).failureOrNull, isA<ValidationFailure>());
  });

  test('two lists holding the same symbol are independent', () async {
    final a = (await create('A')).valueOrNull!;
    final b = (await create('B')).valueOrNull!;
    await repo.addSymbol(a.id, 'TCS');
    await repo.addSymbol(b.id, 'TCS');
    await repo.removeSymbol(a.id, 'TCS');

    final all = await repo.getAll();
    expect(all.firstWhere((w) => w.id == a.id).symbols, isEmpty);
    expect(all.firstWhere((w) => w.id == b.id).symbols, ['TCS']);
  });
}
