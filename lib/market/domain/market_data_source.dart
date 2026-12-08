import 'tick.dart';

/// A stream of live prices. The app has exactly one, and it is the single
/// source of price data everywhere.
///
/// The mock implementation generates ticks locally; a broker WebSocket would
/// be a second implementation of this same interface, with nothing else in
/// the app changing.
abstract interface class MarketDataSource {
  /// Broadcast stream of ticks for all symbols.
  Stream<Tick> get ticks;

  bool get isRunning;

  /// Average ticks per second for each symbol.
  double get ticksPerSecondPerSymbol;

  void start();

  void stop();

  /// Changes the tick rate. Takes effect immediately if running.
  void setTickRate(double ticksPerSecondPerSymbol);

  /// Stops the feed and closes the stream.
  void dispose();
}
