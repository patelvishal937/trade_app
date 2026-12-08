import 'dart:async';

import 'package:trade_app/market/domain/market_data_source.dart';
import 'package:trade_app/market/domain/tick.dart';

/// A market feed that emits only what a test tells it to.
class FakeMarketDataSource implements MarketDataSource {
  final StreamController<Tick> _controller = StreamController<Tick>.broadcast(sync: true);
  bool _running = false;
  double _rate = 2;

  void emit(Tick tick) => _controller.add(tick);

  @override
  Stream<Tick> get ticks => _controller.stream;

  @override
  bool get isRunning => _running;

  @override
  double get ticksPerSecondPerSymbol => _rate;

  @override
  void start() => _running = true;

  @override
  void stop() => _running = false;

  @override
  void setTickRate(double ticksPerSecondPerSymbol) => _rate = ticksPerSecondPerSymbol;

  @override
  void dispose() {
    _running = false;
    if (!_controller.isClosed) _controller.close();
  }
}
