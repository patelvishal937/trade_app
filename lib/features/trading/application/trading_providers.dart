import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/money/money.dart';
import '../../../market/application/market_providers.dart';
import '../../portfolio/application/portfolio_providers.dart';
import '../../portfolio/domain/holding.dart';
import '../data/drift_trade_ledger.dart';
import '../data/drift_trading_repositories.dart';
import '../domain/order.dart';
import '../domain/place_order.dart';
import '../domain/trading_repositories.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => DriftWalletRepository(ref.watch(databaseProvider)),
);

final orderRepositoryProvider = Provider<OrderRepository>((ref) => DriftOrderRepository(ref.watch(databaseProvider)));

final tradeLedgerProvider = Provider<TradeLedger>((ref) => DriftTradeLedger(ref.watch(databaseProvider)));

final placeOrderProvider = Provider<PlaceOrder>(
  (ref) => PlaceOrder(
    ledger: ref.watch(tradeLedgerProvider),
    wallet: ref.watch(walletRepositoryProvider),
    holdings: ref.watch(holdingsRepositoryProvider),
    currentPrice: ref.watch(priceReaderProvider),
  ),
);

final balanceProvider = StreamProvider<Money>((ref) => ref.watch(walletRepositoryProvider).watchBalance());

final ordersProvider = StreamProvider<List<Order>>((ref) => ref.watch(orderRepositoryProvider).watchOrders());

final heldPositionProvider = Provider.family<AsyncValue<Holding?>, String>(
  (ref, symbol) =>
      ref.watch(holdingsProvider).whenData((holdings) => holdings.where((h) => h.symbol == symbol).firstOrNull),
);

final heldQuantityProvider = Provider.family<AsyncValue<int>, String>(
  (ref, symbol) => ref.watch(heldPositionProvider(symbol)).whenData((holding) => holding?.quantity ?? 0),
);
