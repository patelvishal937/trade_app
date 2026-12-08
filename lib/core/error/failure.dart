/// An expected, user-facing reason an operation could not complete.
///
/// Sealed so that every `switch` over a failure is checked by the compiler.
sealed class Failure {
  const Failure(this.message);

  /// A short sentence that can be shown to the user as-is.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Input broke a rule, e.g. a blank watchlist name or a fractional quantity.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// A buy order costs more than the wallet balance.
final class InsufficientFundsFailure extends Failure {
  const InsufficientFundsFailure(super.message);
}

/// A sell order is for more shares than are held, or none are held.
final class InsufficientHoldingFailure extends Failure {
  const InsufficientHoldingFailure(super.message);
}

/// Reading or writing local storage failed unexpectedly.
final class StorageFailure extends Failure {
  const StorageFailure(super.message, [this.cause]);

  final Object? cause;
}
