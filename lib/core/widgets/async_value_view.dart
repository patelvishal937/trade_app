import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'empty_state.dart';

/// Renders the loading, error and data states of an [AsyncValue], so every
/// screen backed by a stream handles all three the same way.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({super.key, required this.value, required this.data, this.onRetry});

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => data(value),
      AsyncError() => EmptyState(
        icon: Icons.error_outline,
        title: "Couldn't load this",
        message: 'Something went wrong reading your saved data.',
        actionLabel: onRetry == null ? null : 'Try again',
        onAction: onRetry,
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
