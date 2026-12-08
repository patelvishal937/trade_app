import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'market_providers.dart';

/// User-adjustable feed settings, shown on the settings screen.
@immutable
class FeedConfig {
  const FeedConfig({required this.ticksPerSecondPerSymbol, required this.running});

  final double ticksPerSecondPerSymbol;
  final bool running;

  @override
  bool operator ==(Object other) =>
      other is FeedConfig && other.ticksPerSecondPerSymbol == ticksPerSecondPerSymbol && other.running == running;

  @override
  int get hashCode => Object.hash(ticksPerSecondPerSymbol, running);
}

/// Named rates offered as one-tap presets. Stress is 10 ticks/sec per symbol,
/// 100 ticks/sec across the 10 stocks.
enum FeedPreset {
  normal('Normal', 2),
  busy('Busy', 5),
  stress('Stress', 10);

  const FeedPreset(this.label, this.ticksPerSecondPerSymbol);

  final String label;
  final double ticksPerSecondPerSymbol;
}

class FeedConfigNotifier extends Notifier<FeedConfig> {
  @override
  FeedConfig build() {
    final source = ref.watch(marketDataSourceProvider);
    return FeedConfig(ticksPerSecondPerSymbol: source.ticksPerSecondPerSymbol, running: source.isRunning);
  }

  void setRate(double ticksPerSecondPerSymbol) {
    final source = ref.read(marketDataSourceProvider)..setTickRate(ticksPerSecondPerSymbol);
    state = FeedConfig(ticksPerSecondPerSymbol: source.ticksPerSecondPerSymbol, running: source.isRunning);
  }

  void setRunning(bool running) {
    final source = ref.read(marketDataSourceProvider);
    running ? source.start() : source.stop();
    state = FeedConfig(ticksPerSecondPerSymbol: source.ticksPerSecondPerSymbol, running: source.isRunning);
  }
}

final feedConfigProvider = NotifierProvider<FeedConfigNotifier, FeedConfig>(FeedConfigNotifier.new);
