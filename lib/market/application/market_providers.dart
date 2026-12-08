import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../data/mock_market_data_source.dart';
import '../data/stock_catalog.dart';
import '../domain/market_data_source.dart';
import '../domain/quote.dart';
import 'quote_store.dart';

/// The app's single market feed. Override in tests with a fake source.
final marketDataSourceProvider = Provider<MarketDataSource>((ref) {
  final source = MockMarketDataSource(previousClose: StockCatalog.previousClose, random: Random());
  ref.onDispose(source.dispose);
  source.start();
  return source;
});

/// Latest quote of every symbol. Kept alive for the whole app session.
final quoteStoreProvider = NotifierProvider<QuoteStore, Map<String, Quote>>(QuoteStore.new);

/// The live quote of one symbol.
///
/// `select` compares this symbol's old and new [Quote] with `==`, so a widget
/// watching `quoteProvider('TCS')` rebuilds only on TCS ticks, never on ticks
/// for other symbols. Symbols must come from [StockCatalog].
final quoteProvider = Provider.family<Quote, String>((ref, symbol) {
  return ref.watch(quoteStoreProvider.select((quotes) => quotes[symbol]!));
});

/// Reads the last traded price of a symbol at this instant, without
/// subscribing. Used when an order is submitted: the order executes at the
/// price of that moment.
typedef PriceReader = Money? Function(String symbol);

final priceReaderProvider = Provider<PriceReader>((ref) {
  return (symbol) => ref.read(quoteStoreProvider)[symbol]?.ltp;
});
