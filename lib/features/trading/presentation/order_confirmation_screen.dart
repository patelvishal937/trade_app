import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/money/money_format.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/trading_colors.dart';
import '../../../market/data/stock_catalog.dart';
import '../domain/order.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.executed});

  final ExecutedOrder executed;

  @override
  Widget build(BuildContext context) {
    final order = executed.order;
    final theme = Theme.of(context);
    final colors = context.tradingColors;
    final verb = order.side == OrderSide.buy ? 'Bought' : 'Sold';
    final realised = order.realisedPnl;

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, title: const Text('Order placed')),
      body: ListView(
        padding: const EdgeInsets.all(AppDimens.gutter),
        children: [
          const SizedBox(height: AppDimens.gutter),
          Icon(Icons.check_circle, size: 64, color: colors.gain),
          const SizedBox(height: AppDimens.gutter),
          Text(
            '$verb ${MoneyFormat.quantity(order.quantity)} ${order.symbol}',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.gapSmall),
          Text(
            StockCatalog.nameOf(order.symbol),
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.gutter * 2),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppDimens.gutter),
              child: Column(
                children: [
                  _Line('Price per share', MoneyFormat.rupees(order.price)),
                  _Line('Quantity', MoneyFormat.quantity(order.quantity)),
                  _Line(
                    order.side == OrderSide.buy ? 'Amount paid' : 'Amount received',
                    MoneyFormat.rupees(order.value),
                  ),
                  if (realised != null)
                    _Line(
                      'Realised P&L',
                      MoneyFormat.signedRupees(realised),
                      color: colors.forSign(realised.paise.sign),
                    ),
                  const Divider(height: AppDimens.gutter * 1.5),
                  _Line('Cash balance', MoneyFormat.rupees(executed.balanceAfter)),
                  _Line('Shares now held', MoneyFormat.quantity(executed.quantityHeldAfter)),
                  _Line('Time', DateFormat('d MMM y, HH:mm:ss').format(order.createdAt)),
                  _Line('Order ID', '#${order.id}'),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.gutter),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () => context.go(Routes.holdings), child: const Text('View holdings')),
              ),
              const SizedBox(width: AppDimens.gap + AppDimens.gapSmall),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.canPop() ? context.pop() : context.go(Routes.markets),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.gapSmall + 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Text(value, style: AppTextStyles.figure.copyWith(color: color ?? theme.colorScheme.onSurface)),
        ],
      ),
    );
  }
}
