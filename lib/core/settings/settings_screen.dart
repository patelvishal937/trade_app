import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../market/application/feed_config.dart';
import '../../market/data/mock_market_data_source.dart';
import '../../market/data/stock_catalog.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import 'settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final feed = ref.watch(feedConfigProvider);
    final feedNotifier = ref.read(feedConfigProvider.notifier);
    final symbols = StockCatalog.stocks.length;
    final overall = (feed.ticksPerSecondPerSymbol * symbols).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.gap),
        children: [
          const _SectionHeader('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
                ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) => ref.read(themeModeProvider.notifier).set(selection.first),
            ),
          ),
          const SizedBox(height: AppDimens.gutter),
          const _SectionHeader('Market feed'),
          SwitchListTile(
            title: const Text('Live prices'),
            subtitle: Text(feed.running ? 'Prices are updating' : 'Paused. Prices hold their last value.'),
            value: feed.running,
            onChanged: feedNotifier.setRunning,
          ),
          ListTile(
            title: const Text('Tick rate'),
            subtitle: Text('$overall ticks/sec across $symbols stocks'),
            trailing: Text(
              '${_formatRate(feed.ticksPerSecondPerSymbol)}/s per stock',
              style: AppTextStyles.figure.copyWith(color: theme.colorScheme.onSurface),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.gap),
            child: Slider(
              min: MockMarketDataSource.minRate,
              max: MockMarketDataSource.maxRate,
              divisions: ((MockMarketDataSource.maxRate - MockMarketDataSource.minRate) * 2).round(),
              value: feed.ticksPerSecondPerSymbol,
              label: '${_formatRate(feed.ticksPerSecondPerSymbol)}/s',
              onChanged: feedNotifier.setRate,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
            child: Wrap(
              spacing: AppDimens.gap,
              children: [
                for (final preset in FeedPreset.values)
                  ChoiceChip(
                    label: Text('${preset.label} · ${_formatRate(preset.ticksPerSecondPerSymbol)}/s'),
                    selected: feed.ticksPerSecondPerSymbol == preset.ticksPerSecondPerSymbol,
                    onSelected: (_) => feedNotifier.setRate(preset.ticksPerSecondPerSymbol),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppDimens.gutter, AppDimens.gutter, AppDimens.gutter, 0),
            child: Text(
              'Stress (10/s per stock) sends 100 price updates a second, to check the screens stay smooth under load.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatRate(double rate) =>
      rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : rate.toStringAsFixed(1);
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.gutter, AppDimens.gutter, AppDimens.gutter, AppDimens.gap),
      child: Text(title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}
