import 'tick.dart';

abstract interface class MarketDataSource {
  Stream<Tick> get ticks;

  bool get isRunning;

  double get ticksPerSecondPerSymbol;

  void start();

  void stop();

  void setTickRate(double ticksPerSecondPerSymbol);

  void dispose();
}
