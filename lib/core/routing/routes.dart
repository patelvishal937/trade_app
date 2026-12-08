import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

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

void openTicket(BuildContext context, String symbol, {bool sell = false}) {
  context.push(Routes.ticketFor(symbol, sell: sell));
}
