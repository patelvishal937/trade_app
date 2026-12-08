import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/money/money.dart';
import '../domain/market_data_source.dart';
import '../domain/tick.dart';

/// Generates realistic ticks locally: a bounded random walk on ₹0.05 steps.
///
/// One periodic timer drives every symbol. Each fire moves one randomly
/// chosen symbol, so the total rate is `ticksPerSecondPerSymbol × symbols`.
class MockMarketDataSource implements MarketDataSource {
  MockMarketDataSource({
    required Map<String, Money> previousClose,
    Random? random,
    double ticksPerSecondPerSymbol = defaultRate,
    DateTime Function()? clock,
  })  : _random = random ?? Random(),
        _clock = clock ?? DateTime.now,
        _rate = _clampRate(ticksPerSecondPerSymbol),
        _symbols = previousClose.keys.toList(growable: false),
        _prices = Map.of(previousClose),
        _low = {for (final e in previousClose.entries) e.key: _floorToTick(_percentOf(e.value, 80))},
        _high = {for (final e in previousClose.entries) e.key: _floorToTick(_percentOf(e.value, 120))};

  static const double defaultRate = 2;
  static const double minRate = 0.5;
  static const double maxRate = 20;

  /// Largest single move, in basis points of the current price (0.3%).
  static const int maxStepBps = 30;

  final Random _random;
  final DateTime Function() _clock;
  final List<String> _symbols;
  final Map<String, Money> _prices;
  final Map<String, Money> _low;
  final Map<String, Money> _high;
  final StreamController<Tick> _controller = StreamController<Tick>.broadcast();

  double _rate;
  Timer? _timer;

  @override
  Stream<Tick> get ticks => _controller.stream;

  @override
  bool get isRunning => _timer != null;

  @override
  double get ticksPerSecondPerSymbol => _rate;

  @override
  void start() {
    if (_timer != null || _controller.isClosed || _symbols.isEmpty) return;
    _timer = Timer.periodic(_interval, (_) => emitNext());
  }

  @override
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void setTickRate(double ticksPerSecondPerSymbol) {
    _rate = _clampRate(ticksPerSecondPerSymbol);
    if (isRunning) {
      stop();
      start();
    }
  }

  @override
  void dispose() {
    stop();
    unawaited(_controller.close());
  }

  /// Moves one random symbol by one step and emits the tick. Public for
  /// deterministic tests driven by a seeded [Random].
  @visibleForTesting
  Tick emitNext() {
    final symbol = _symbols[_random.nextInt(_symbols.length)];
    final current = _prices[symbol]!;
    final maxSteps = max(1, current.paise * maxStepBps ~/ 10000 ~/ Money.tickSizePaise);
    final steps = _random.nextInt(maxSteps) + 1;
    final sign = _random.nextBool() ? 1 : -1;

    var next = Money.paise(current.paise + sign * steps * Money.tickSizePaise);
    if (next > _high[symbol]! || next < _low[symbol]!) {
      // Bounce off the daily band instead of sticking to it.
      next = Money.paise(current.paise - sign * steps * Money.tickSizePaise);
    }
    if (next.paise < Money.tickSizePaise) next = const Money.paise(Money.tickSizePaise);

    _prices[symbol] = next;
    final tick = Tick(symbol: symbol, price: next, at: _clock());
    if (!_controller.isClosed) _controller.add(tick);
    return tick;
  }

  Duration get _interval {
    final perSecond = _rate * _symbols.length;
    return Duration(microseconds: max(1000, (Duration.microsecondsPerSecond / perSecond).round()));
  }

  static double _clampRate(double rate) => rate.clamp(minRate, maxRate).toDouble();

  static Money _percentOf(Money value, int percent) => Money.paise(value.paise * percent ~/ 100);

  static Money _floorToTick(Money value) =>
      Money.paise(max(Money.tickSizePaise, value.paise - value.paise % Money.tickSizePaise));
}
