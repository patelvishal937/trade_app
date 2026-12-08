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
import '../../../market/application/market_providers.dart';
import '../../../market/data/stock_catalog.dart';
import '../../../market/presentation/quote_row.dart';
import '../application/ticket_controller.dart';
import '../application/trading_providers.dart';
import '../domain/order.dart';
import '../domain/order_validator.dart';

/// Market order ticket. The value shown follows the live price; the order
/// fills at the LTP of the moment Buy or Sell is pressed.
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ticketControllerProvider(_args));
    final controller = ref.read(ticketControllerProvider(_args).notifier);
    final colors = context.tradingColors;
    final sideColor = state.side == OrderSide.buy ? colors.gain : colors.loss;

    return Scaffold(
      appBar: AppBar(title: Text('${state.side.label} ${widget.symbol}')),
      // The button lives in the body, not bottomNavigationBar, so it rides
      // above the keyboard instead of being hidden by it.
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppDimens.gutter),
              children: [
                _TicketHeader(symbol: widget.symbol),
                const SizedBox(height: AppDimens.gutter + AppDimens.gap),
                SegmentedButton<OrderSide>(
                  segments: const [
                    ButtonSegment(value: OrderSide.buy, label: Text('Buy')),
                    ButtonSegment(value: OrderSide.sell, label: Text('Sell')),
                  ],
                  selected: {state.side},
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: sideColor.withValues(alpha: 0.18),
                    selectedForegroundColor: sideColor,
                  ),
                  onSelectionChanged: state.submitting ? null : (selection) => controller.setSide(selection.first),
                ),
                const SizedBox(height: AppDimens.gutter + AppDimens.gap),
                TextField(
                  key: const ValueKey('quantity'),
                  controller: _quantity,
                  autofocus: true,
                  enabled: !state.submitting,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
                  style: AppTextStyles.figureLarge,
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    hintText: '0',
                    suffixText: 'shares',
                    errorText: state.error,
                    errorMaxLines: 3,
                  ),
                  onChanged: (_) => controller.clearError(),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: AppDimens.gutter),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _quantity,
                  builder: (context, value, _) =>
                      _OrderSummary(symbol: widget.symbol, side: state.side, quantityText: value.text),
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.gutter),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  key: const ValueKey('submit'),
                  style: FilledButton.styleFrom(backgroundColor: sideColor, foregroundColor: Colors.white),
                  onPressed: state.submitting ? null : _submit,
                  child: state.submitting
                      ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : Text('${state.side.label} ${widget.symbol}', style: const TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ),
        ],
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(symbol, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppDimens.gapSmall),
              Text(
                StockCatalog.nameOf(symbol),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        PriceFlash(
          direction: quote.direction.sign,
          version: quote.updatedAt,
          borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.gap, vertical: AppDimens.gapSmall),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(MoneyFormat.rupees(quote.ltp), style: AppTextStyles.figureLarge),
                const SizedBox(height: AppDimens.gapSmall),
                ChangeText(change: quote.change, basisPoints: quote.changeBps),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Live price, estimated value and what the user can afford or sell.
class _OrderSummary extends ConsumerWidget {
  const _OrderSummary({required this.symbol, required this.side, required this.quantityText});

  final String symbol;
  final OrderSide side;
  final String quantityText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ltp = ref.watch(quoteProvider(symbol).select((quote) => quote.ltp));
    final balance = ref.watch(balanceProvider).value;
    final held = ref.watch(heldQuantityProvider(symbol)).value;
    final quantity = OrderValidator.parseQuantity(quantityText).valueOrNull;
    final value = quantity == null ? null : ltp.times(quantity);
    final colors = context.tradingColors;
    final theme = Theme.of(context);

    final String? warning = switch ((quantity, balance, held)) {
      (final int q, final Money cash, final int shares) => OrderValidator.checkAffordable(
        side: side,
        symbol: symbol,
        quantity: q,
        price: ltp,
        balance: cash,
        heldQuantity: shares,
      )?.message,
      _ => null,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.gutter),
        child: Column(
          children: [
            _SummaryLine(label: 'Market price', value: MoneyFormat.rupees(ltp)),
            _SummaryLine(
              label: 'Estimated value',
              value: value == null ? '—' : MoneyFormat.rupees(value),
              emphasise: true,
            ),
            const Divider(height: AppDimens.gutter * 1.5),
            if (side == OrderSide.buy)
              _SummaryLine(label: 'Available cash', value: balance == null ? '—' : MoneyFormat.rupees(balance))
            else
              _SummaryLine(label: 'Shares held', value: held == null ? '—' : MoneyFormat.quantity(held)),
            if (warning != null) ...[
              const SizedBox(height: AppDimens.gap),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: colors.loss),
                  const SizedBox(width: AppDimens.gap),
                  Expanded(
                    child: Text(warning, style: theme.textTheme.bodySmall?.copyWith(color: colors.loss)),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppDimens.gap),
            Text(
              'Market order. Fills at the live price when you tap ${side.label}.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value, this.emphasise = false});

  final String label;
  final String value;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gapSmall),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Text(
            value,
            style: (emphasise ? AppTextStyles.price : AppTextStyles.figure).copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
