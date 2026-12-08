import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Route paths, in one place so features navigate without importing each
/// other's screens.
abstract final class Routes {
  static const String markets = '/markets';
  static const String watchlists = '/watchlists';
  static const String holdings = '/holdings';
  static const String orders = '/orders';
  static const String settings = '/settings';
  static const String ticket = '/trade/:symbol';
  static const String confirmation = '/order-confirmation';

  static String ticketFor(String symbol, {bool sell = false}) => '/trade/$symbol${sell ? '?side=sell' : ''}';
}

/// Opens the buy/sell ticket pre-filled with [symbol].
void openTicket(BuildContext context, String symbol, {bool sell = false}) {
  context.push(Routes.ticketFor(symbol, sell: sell));
}
