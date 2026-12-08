import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/money/money_format.dart';
import '../../../core/routing/routes.dart';
import '../../../core/settings/settings_action.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/trading_colors.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/trading_providers.dart';
import '../domain/order.dart';

/// Cash balance and every filled order, newest first.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Orders'), actions: const [SettingsAction()]),
      body: Column(
        children: [
          const _BalanceBanner(),
          const Divider(height: 1),
          Expanded(
            child: AsyncValueView(
              value: orders,
              onRetry: () => ref.invalidate(ordersProvider),
              data: (orders) {
                if (orders.isEmpty) {
                  return EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No orders yet',
                    message: 'Orders you place appear here with their price and value.',
                    actionLabel: 'Go to Markets',
                    onAction: () => context.go(Routes.markets),
                  );
                }
                return ListView.separated(
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: AppDimens.gutter),
                  itemBuilder: (context, index) => _OrderRow(order: orders[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceBanner extends ConsumerWidget {
  const _BalanceBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).value;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppDimens.gutter),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Cash balance',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Text(balance == null ? '—' : MoneyFormat.rupees(balance), style: AppTextStyles.figureLarge),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  static final DateFormat _time = DateFormat('d MMM, HH:mm:ss');

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.tradingColors;
    final sideColor = order.side == OrderSide.buy ? colors.gain : colors.loss;
    final realised = order.realisedPnl;
    final muted = theme.colorScheme.onSurfaceVariant;

    return SizedBox(
      height: AppDimens.rowHeight + AppDimens.gap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
        child: Row(
          children: [
            Container(
              width: 44,
              padding: const EdgeInsets.symmetric(vertical: AppDimens.gapSmall),
              decoration: BoxDecoration(
                color: sideColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
              ),
              child: Text(
                order.side.label.toUpperCase(),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(color: sideColor, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: AppDimens.gutter - AppDimens.gapSmall),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.symbol, style: AppTextStyles.symbol.copyWith(color: theme.colorScheme.onSurface)),
                  const SizedBox(height: AppDimens.gapSmall),
                  Text(
                    '${MoneyFormat.quantity(order.quantity)} × ${MoneyFormat.amount(order.price)} · ${_time.format(order.createdAt)}',
                    style: AppTextStyles.caption.copyWith(color: muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  MoneyFormat.rupees(order.value),
                  style: AppTextStyles.figure.copyWith(color: theme.colorScheme.onSurface),
                ),
                if (realised != null) ...[
                  const SizedBox(height: AppDimens.gapSmall),
                  Text(
                    'P&L ${MoneyFormat.signedRupees(realised)}',
                    style: AppTextStyles.change.copyWith(color: colors.forSign(realised.paise.sign)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
