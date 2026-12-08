import 'holding.dart';

abstract interface class HoldingsRepository {
  Stream<List<Holding>> watchHoldings();

  Future<Holding?> holdingOf(String symbol);
}
