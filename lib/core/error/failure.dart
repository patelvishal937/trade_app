sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class InsufficientFundsFailure extends Failure {
  const InsufficientFundsFailure(super.message);
}

final class InsufficientHoldingFailure extends Failure {
  const InsufficientHoldingFailure(super.message);
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message, [this.cause]);

  final Object? cause;
}
