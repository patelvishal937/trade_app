import 'package:go_router/go_router.dart';

import '../core/routing/routes.dart';
import '../core/settings/settings_screen.dart';
import '../features/markets/presentation/markets_screen.dart';
import '../features/portfolio/presentation/holdings_screen.dart';
import '../features/trading/domain/order.dart';
import '../features/trading/presentation/order_confirmation_screen.dart';
import '../features/trading/presentation/orders_screen.dart';
import '../features/trading/presentation/ticket_screen.dart';
import '../features/watchlist/presentation/watchlists_screen.dart';
import '../market/data/stock_catalog.dart';
import 'home_shell.dart';

/// Builds the app's routes: four tabs in a shell, with the ticket,
/// confirmation and settings pushed full screen above them.
GoRouter buildRouter({String initialLocation = Routes.markets}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.markets, builder: (_, _) => const MarketsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.watchlists, builder: (_, _) => const WatchlistsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.holdings, builder: (_, _) => const HoldingsScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.orders, builder: (_, _) => const OrdersScreen())],
          ),
        ],
      ),
      GoRoute(
        path: Routes.ticket,
        redirect: (_, state) => StockCatalog.contains(state.pathParameters['symbol'] ?? '') ? null : Routes.markets,
        builder: (_, state) => TicketScreen(
          symbol: state.pathParameters['symbol']!,
          initialSide: OrderSide.parse(state.uri.queryParameters['side']),
        ),
      ),
      GoRoute(
        path: Routes.confirmation,
        // The confirmation needs the executed order; without it (for example
        // after a restart restores the URL) there is nothing to confirm.
        redirect: (_, state) => state.extra is ExecutedOrder ? null : Routes.orders,
        builder: (_, state) => OrderConfirmationScreen(executed: state.extra! as ExecutedOrder),
      ),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
    ],
  );
}
