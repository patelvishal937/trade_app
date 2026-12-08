import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../data/mock_market_data_source.dart';
import '../data/stock_catalog.dart';
import '../domain/market_data_source.dart';
import '../domain/quote.dart';
import 'quote_store.dart';

final marketDataSourceProvider = Provider<MarketDataSource>((ref) {
  final source = MockMarketDataSource(previousClose: StockCatalog.previousClose, random: Random());
  ref.onDispose(source.dispose);
  source.start();
  return source;
});

final quoteStoreProvider = NotifierProvider<QuoteStore, Map<String, Quote>>(QuoteStore.new);

final quoteProvider = Provider.family<Quote, String>((ref, symbol) {
  return ref.watch(quoteStoreProvider.select((quotes) => quotes[symbol]!));
});

typedef PriceReader = Money? Function(String symbol);

final priceReaderProvider = Provider<PriceReader>((ref) {
  return (symbol) => ref.read(quoteStoreProvider)[symbol]?.ltp;
});
