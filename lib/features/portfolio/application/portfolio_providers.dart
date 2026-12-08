import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../market/application/market_providers.dart';
import '../../../market/domain/quote.dart';
import '../data/drift_holdings_repository.dart';
import '../domain/build_portfolio_snapshot.dart';
import '../domain/holding.dart';
import '../domain/holdings_repository.dart';
import '../domain/holdings_sort.dart';
import '../domain/portfolio_snapshot.dart';

final holdingsRepositoryProvider = Provider<HoldingsRepository>(
  (ref) => DriftHoldingsRepository(ref.watch(databaseProvider)),
);

final holdingsProvider = StreamProvider<List<Holding>>((ref) => ref.watch(holdingsRepositoryProvider).watchHoldings());

class HoldingsSortNotifier extends Notifier<HoldingsSort> {
  @override
  HoldingsSort build() => HoldingsSort.defaultSort;

  void set(HoldingsSort sort) => state = sort;
}

final holdingsSortProvider = NotifierProvider<HoldingsSortNotifier, HoldingsSort>(HoldingsSortNotifier.new);

/// The portfolio valued at the latest prices. The providers below narrow it so
/// each widget rebuilds only when its own numbers change.
///
/// Prices are pushed in with `listen`, so the snapshot is recomputed the
/// moment a tick arrives (cheap for a handful of holdings). It is never left
/// stale for a widget to recompute lazily in the middle of a build.
class PortfolioSnapshotNotifier extends Notifier<AsyncValue<PortfolioSnapshot>> {
  @override
  AsyncValue<PortfolioSnapshot> build() {
    final holdings = ref.watch(holdingsProvider);
    final sort = ref.watch(holdingsSortProvider);
    ref.listen(quoteStoreProvider, (_, quotes) => state = _value(holdings, quotes, sort));
    return _value(holdings, ref.read(quoteStoreProvider), sort);
  }

  static AsyncValue<PortfolioSnapshot> _value(
    AsyncValue<List<Holding>> holdings,
    Map<String, Quote> quotes,
    HoldingsSort sort,
  ) => holdings.whenData(
    (list) => const BuildPortfolioSnapshot()(holdings: list, priceOf: (symbol) => quotes[symbol]?.ltp, sort: sort),
  );
}

final portfolioSnapshotProvider = NotifierProvider<PortfolioSnapshotNotifier, AsyncValue<PortfolioSnapshot>>(
  PortfolioSnapshotNotifier.new,
);

/// The row order. Changes only when rows swap places, not on every tick.
final holdingSymbolsProvider = Provider<AsyncValue<SymbolOrder>>(
  (ref) => ref.watch(portfolioSnapshotProvider).whenData((snapshot) => SymbolOrder(snapshot.symbols)),
);

final holdingLineProvider = Provider.family<HoldingLine?, String>(
  (ref, symbol) => ref.watch(portfolioSnapshotProvider.select((snapshot) => snapshot.value?.lineFor(symbol))),
);

final portfolioSummaryProvider = Provider<PortfolioSummary>(
  (ref) => ref.watch(portfolioSnapshotProvider.select((snapshot) => snapshot.value?.summary ?? PortfolioSummary.empty)),
);

/// A list of symbols compared by content, so an unchanged order does not
/// notify listeners.
final class SymbolOrder {
  SymbolOrder(List<String> symbols) : symbols = List.unmodifiable(symbols);

  final List<String> symbols;

  @override
  bool operator ==(Object other) => other is SymbolOrder && const ListEquality<String>().equals(other.symbols, symbols);

  @override
  int get hashCode => const ListEquality<String>().hash(symbols);
}
