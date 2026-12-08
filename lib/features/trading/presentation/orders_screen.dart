import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/money/money_format.dart';
import '../../../core/routing/routes.dart';
import '../../../core/settings/settings_action.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/price_text.dart';
import '../../../core/widgets/symbol_avatar.dart';
import '../../markets/presentation/market_widgets.dart';
import '../../../core/theme/trading_colors.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/trading_providers.dart';
import '../domain/order.dart';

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
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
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
      padding: const EdgeInsets.fromLTRB(AppDimens.gutter, AppDimens.gapSmall, AppDimens.gutter, AppDimens.gap),
      child: HeroGlow(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cash balance',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 10),
            if (balance == null)
              Text('—', style: AppTextStyles.display.copyWith(color: theme.colorScheme.onSurface))
            else
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: PriceText(balance, style: AppTextStyles.display.copyWith(color: theme.colorScheme.onSurface)),
              ),
            const SizedBox(height: 6),
            Text('Available to trade', style: AppTextStyles.change.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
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
            Stack(
              clipBehavior: Clip.none,
              children: [
                SymbolAvatar(symbol: order.symbol, size: 42),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: sideColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: theme.scaffoldBackgroundColor, width: 2),
                    ),
                    child: Text(
                      order.side.label.toUpperCase(),
                      style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${order.side == OrderSide.buy ? 'Bought' : 'Sold'} ${order.symbol}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.symbol.copyWith(color: theme.colorScheme.onSurface),
                  ),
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
            const SizedBox(width: AppDimens.gap),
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
