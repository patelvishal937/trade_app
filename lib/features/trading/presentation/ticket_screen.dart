import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/trading_colors.dart';
import '../../../core/widgets/change_text.dart';
import '../../../core/widgets/price_flash.dart';
import '../../../core/widgets/price_text.dart';
import '../../../core/widgets/symbol_avatar.dart';
import '../../markets/presentation/market_widgets.dart';
import '../../../market/application/market_providers.dart';
import '../../../market/data/stock_catalog.dart';
import '../../../market/presentation/quote_row.dart';
import '../application/ticket_controller.dart';
import '../application/trading_providers.dart';
import '../domain/order.dart';
import '../domain/order_validator.dart';

class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.symbol, required this.initialSide});

  final String symbol;
  final OrderSide initialSide;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final TextEditingController _quantity = TextEditingController();

  TicketArgs get _args => (symbol: widget.symbol, side: widget.initialSide);

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final executed = await ref.read(ticketControllerProvider(_args).notifier).submit(_quantity.text);
    if (executed == null || !mounted) return;
    context.pushReplacement(Routes.confirmation, extra: executed);
  }

  void _setQuantity(int value) {
    final clamped = value.clamp(0, 9999999);
    final text = clamped == 0 ? '' : '$clamped';
    _quantity.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    ref.read(ticketControllerProvider(_args).notifier).clearError();
  }

  int get _current => int.tryParse(_quantity.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ticketControllerProvider(_args));
    final controller = ref.read(ticketControllerProvider(_args).notifier);
    final colors = context.tradingColors;
    final theme = Theme.of(context);
    final isBuy = state.side == OrderSide.buy;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: 52,
        titleTextStyle: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        title: Text('${state.side.label} ${widget.symbol}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(
                AppDimens.gutter,
                AppDimens.gapSmall,
                AppDimens.gutter,
                AppDimens.gutter,
              ),
              children: [
                _TicketHeader(symbol: widget.symbol),
                const SizedBox(height: AppDimens.gutter),
                _SideToggle(side: state.side, onChanged: state.submitting ? null : controller.setSide),
                const SizedBox(height: 12),
                _QuantityCard(
                  controller: _quantity,
                  enabled: !state.submitting,
                  error: state.error,
                  onChanged: (_) => controller.clearError(),
                  onSubmitted: (_) => _submit(),
                  onStep: (delta) => _setQuantity(_current + delta),
                  onPick: _setQuantity,
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _quantity,
                  builder: (context, value, _) =>
                      _PositionCard(symbol: widget.symbol, side: state.side, quantityText: value.text),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (MediaQuery.viewInsetsOf(context).bottom > 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            foregroundColor: theme.colorScheme.onSurfaceVariant,
                          ),
                          onPressed: () => FocusScope.of(context).unfocus(),
                          icon: const Icon(Icons.keyboard_hide_outlined, size: 18),
                          label: const Text('Done'),
                        ),
                      ),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _quantity,
                      builder: (context, value, _) => _OrderBar(
                        symbol: widget.symbol,
                        side: state.side,
                        quantityText: value.text,
                        showWarning: state.error == null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        key: const ValueKey('submit'),
                        style: isBuy
                            ? null
                            : FilledButton.styleFrom(backgroundColor: colors.loss, foregroundColor: Colors.black),
                        onPressed: state.submitting ? null : _submit,
                        child: state.submitting
                            ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                            : Text('${state.side.label} ${widget.symbol}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SideToggle extends StatelessWidget {
  const _SideToggle({required this.side, required this.onChanged});

  final OrderSide side;
  final ValueChanged<OrderSide>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.tradingColors;
    final track = theme.inputDecorationTheme.fillColor ?? colors.surfaceRaised;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(AppDimens.radius)),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: side == OrderSide.buy ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppDimens.radius - 3),
                  border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.06)),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final option in OrderSide.values)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: option == side,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onChanged == null || option == side ? null : () => onChanged!(option),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 180),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: option != side
                                ? theme.colorScheme.onSurfaceVariant
                                : (option == OrderSide.buy ? colors.gain : colors.loss),
                          ),
                          child: Text(option.label),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityCard extends StatelessWidget {
  const _QuantityCard({
    required this.controller,
    required this.enabled,
    required this.error,
    required this.onChanged,
    required this.onSubmitted,
    required this.onStep,
    required this.onPick,
  });

  final TextEditingController controller;
  final bool enabled;
  final String? error;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<int> onStep;
  final ValueChanged<int> onPick;

  static const _presets = [1, 5, 10, 25, 50];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.tradingColors;
    final muted = theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
        border: Border.all(color: error == null ? Colors.transparent : colors.loss.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Text('Quantity', style: AppTextStyles.caption.copyWith(color: muted)),
          const SizedBox(height: 6),
          Row(
            children: [
              _StepButton(icon: Icons.remove_rounded, onTap: enabled ? () => onStep(-1) : null),
              Expanded(
                child: TextField(
                  key: const ValueKey('quantity'),
                  controller: controller,
                  enabled: enabled,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
                  style: AppTextStyles.display.copyWith(fontSize: 40, color: theme.colorScheme.onSurface),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    hintText: '0',
                    hintStyle: AppTextStyles.display.copyWith(fontSize: 40, color: muted.withValues(alpha: 0.45)),
                  ),
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                ),
              ),
              _StepButton(icon: Icons.add_rounded, onTap: enabled ? () => onStep(1) : null),
            ],
          ),
          const SizedBox(height: 4),
          Text('shares', style: AppTextStyles.caption.copyWith(color: muted)),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              error!,
              textAlign: TextAlign.center,
              maxLines: 3,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.loss, fontWeight: FontWeight.w500),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              for (final preset in _presets) ...[
                if (preset != _presets.first) const SizedBox(width: 6),
                Expanded(
                  child: _PresetChip(label: '$preset', onTap: enabled ? () => onPick(preset) : null),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tradingColors;
    return Material(
      color: colors.surfaceRaised,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(dimension: 44, child: Icon(icon, size: 22)),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: context.tradingColors.surfaceRaised,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 34,
          child: Center(
            child: Text(label, style: AppTextStyles.figure.copyWith(fontSize: 14, color: theme.colorScheme.onSurface)),
          ),
        ),
      ),
    );
  }
}

class _TicketHeader extends ConsumerWidget {
  const _TicketHeader({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final theme = Theme.of(context);
    return HeroGlow(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SymbolAvatar(symbol: symbol, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            symbol,
                            maxLines: 1,
                            style: AppTextStyles.symbol.copyWith(color: theme.colorScheme.onSurface),
                          ),
                          Text(
                            StockCatalog.nameOf(symbol),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: PriceFlash(
                    direction: quote.direction.sign,
                    version: quote.updatedAt,
                    borderRadius: BorderRadius.circular(8),
                    child: PriceText(
                      quote.ltp,
                      style: AppTextStyles.display.copyWith(fontSize: 34, color: theme.colorScheme.onSurface),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: ChangePill(change: quote.change, basisPoints: quote.changeBps, showCurrency: true),
                    ),
                    const SizedBox(width: 6),
                    Text('· Today', style: AppTextStyles.change.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(width: 92, height: 56, child: SymbolSparkline(symbol: symbol, fill: true)),
        ],
      ),
    );
  }
}

class _OrderBar extends ConsumerWidget {
  const _OrderBar({required this.symbol, required this.side, required this.quantityText, required this.showWarning});

  final String symbol;
  final OrderSide side;
  final String quantityText;
  final bool showWarning;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ltp = ref.watch(quoteProvider(symbol).select((quote) => quote.ltp));
    final balance = ref.watch(balanceProvider).value;
    final held = ref.watch(heldQuantityProvider(symbol)).value;
    final quantity = OrderValidator.parseQuantity(quantityText).valueOrNull;
    final value = quantity == null ? null : ltp.times(quantity);
    final colors = context.tradingColors;
    final theme = Theme.of(context);
    final labelStyle = AppTextStyles.caption.copyWith(fontSize: 12, color: theme.colorScheme.onSurfaceVariant);

    final String? warning = switch ((quantity, balance, held)) {
      (final int q, final Money cash, final int shares) when showWarning => OrderValidator.checkAffordable(
        side: side,
        symbol: symbol,
        quantity: q,
        price: ltp,
        balance: cash,
        heldQuantity: shares,
      )?.message,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimated value', style: labelStyle),
                  const SizedBox(height: 4),
                  Text(
                    value == null ? '—' : MoneyFormat.rupees(value),
                    style: AppTextStyles.figureLarge.copyWith(fontSize: 20, color: theme.colorScheme.onSurface),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(side == OrderSide.buy ? 'Available cash' : 'Shares held', style: labelStyle),
                const SizedBox(height: 4),
                Text(
                  side == OrderSide.buy
                      ? (balance == null ? '—' : MoneyFormat.rupees(balance))
                      : (held == null ? '—' : MoneyFormat.quantity(held)),
                  style: AppTextStyles.figure.copyWith(color: theme.colorScheme.onSurface),
                ),
              ],
            ),
          ],
        ),
        if (warning != null) ...[
          const SizedBox(height: AppDimens.gapSmall),
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: colors.loss),
              const SizedBox(width: AppDimens.gap),
              Expanded(
                child: Text(warning, maxLines: 2, style: theme.textTheme.bodySmall?.copyWith(color: colors.loss)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PositionCard extends ConsumerWidget {
  const _PositionCard({required this.symbol, required this.side, required this.quantityText});

  final String symbol;
  final OrderSide side;
  final String quantityText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ltp = ref.watch(quoteProvider(symbol).select((quote) => quote.ltp));
    final position = ref.watch(heldPositionProvider(symbol)).value;
    final quantity = OrderValidator.parseQuantity(quantityText).valueOrNull;
    final theme = Theme.of(context);
    final noteStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    final lines = <Widget>[_SummaryLine(label: 'Market price', value: MoneyFormat.rupees(ltp))];
    if (position == null) {
      lines.add(_SummaryLine(label: 'Your position', value: side == OrderSide.sell ? 'None to sell' : 'None yet'));
    } else {
      final average = position.averageCost;
      final current = ltp.times(position.quantity);
      final pnl = current - position.invested;
      lines.addAll([
        const Divider(height: 14),
        _SummaryLine(label: 'Shares held', value: MoneyFormat.quantity(position.quantity)),
        _SummaryLine(label: 'Avg buy price', value: MoneyFormat.rupees(average)),
        _SummaryLine(label: 'Invested', value: MoneyFormat.rupees(position.invested)),
        _SummaryLine(label: 'Current value', value: MoneyFormat.rupees(current)),
        _PnlLine(label: 'Unrealised P&L', pnl: pnl, basisPoints: basisPoints(pnl, position.invested)),
      ]);
      if (side == OrderSide.sell && quantity != null && quantity <= position.quantity) {
        final cost = average.times(quantity);
        final realised = ltp.times(quantity) - cost;
        lines.add(_PnlLine(label: 'P&L on this sale', pnl: realised, basisPoints: basisPoints(realised, cost)));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter, vertical: 10),
            child: Column(children: lines),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.bolt_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text('Market order · fills at the live price when you tap ${side.label}.', style: noteStyle),
            ),
          ],
        ),
      ],
    );
  }
}

class _PnlLine extends StatelessWidget {
  const _PnlLine({required this.label, required this.pnl, required this.basisPoints});

  final String label;
  final Money pnl;
  final int basisPoints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          ChangeText(change: pnl, basisPoints: basisPoints, showCurrency: true, style: AppTextStyles.figure),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Text(value, style: AppTextStyles.figure.copyWith(color: theme.colorScheme.onSurface)),
        ],
      ),
    );
  }
}
