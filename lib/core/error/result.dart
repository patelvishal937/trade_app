import 'failure.dart';

/// The outcome of an operation that can fail in an expected way.
///
/// Expected outcomes (not enough money, invalid input) are values, so callers
/// must handle them. Exceptions are reserved for programming errors.
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;

  /// The value if this is [Ok], otherwise `null`.
  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  /// The failure if this is [Err], otherwise `null`.
  Failure? get failureOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(:final failure) => failure,
      };

  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) => switch (this) {
        Ok<T>(:final value) => onOk(value),
        Err<T>(:final failure) => onErr(failure),
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
