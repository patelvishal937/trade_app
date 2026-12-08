import 'holding.dart';

/// Read access to holdings. Writes happen only through the trading ledger,
/// so a holding can never change without a matching order and cash movement.
abstract interface class HoldingsRepository {
  Stream<List<Holding>> watchHoldings();

  /// The holding of [symbol], or `null` if none is held.
  Future<Holding?> holdingOf(String symbol);
}
