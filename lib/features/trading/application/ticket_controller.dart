import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../domain/order.dart';
import 'trading_providers.dart';

@immutable
class TicketState {
  const TicketState({required this.side, this.submitting = false, this.error});

  final OrderSide side;
  final bool submitting;

  /// The reason the last submit was rejected, shown under the quantity field.
  final String? error;

  TicketState copyWith({OrderSide? side, bool? submitting, String? error, bool clearError = false}) => TicketState(
    side: side ?? this.side,
    submitting: submitting ?? this.submitting,
    error: clearError ? null : (error ?? this.error),
  );

  @override
  bool operator ==(Object other) =>
      other is TicketState && other.side == side && other.submitting == submitting && other.error == error;

  @override
  int get hashCode => Object.hash(side, submitting, error);
}

/// The buy/sell ticket for one symbol and starting side.
typedef TicketArgs = ({String symbol, OrderSide side});

class TicketController extends Notifier<TicketState> {
  TicketController(this.args);

  final TicketArgs args;

  @override
  TicketState build() => TicketState(side: args.side);

  void setSide(OrderSide side) => state = state.copyWith(side: side, clearError: true);

  void clearError() {
    if (state.error != null) state = state.copyWith(clearError: true);
  }

  /// Places the order. Returns the executed order, or `null` if it was
  /// rejected (the reason is in [TicketState.error]) or a submit is already
  /// running (a double tap places one order, not two).
  Future<ExecutedOrder?> submit(String quantityText) async {
    if (state.submitting) return null;
    state = state.copyWith(submitting: true, clearError: true);

    final result = await ref.read(placeOrderProvider)(
      symbol: args.symbol,
      side: state.side,
      quantityText: quantityText,
    );
    if (!ref.mounted) return result.valueOrNull;

    switch (result) {
      case Ok(:final value):
        state = state.copyWith(submitting: false);
        return value;
      case Err(:final failure):
        state = state.copyWith(submitting: false, error: failure.message);
        return null;
    }
  }
}

final ticketControllerProvider = NotifierProvider.autoDispose.family<TicketController, TicketState, TicketArgs>(
  TicketController.new,
);
