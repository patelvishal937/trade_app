import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';

abstract final class WatchlistName {
  static const int maxLength = 30;

  static Result<String> validate(String raw, {required Iterable<String> existingNames}) {
    final name = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) return const Err(ValidationFailure('Enter a name'));
    if (name.length > maxLength) {
      return const Err(ValidationFailure('Keep the name to $maxLength characters or fewer'));
    }
    final key = keyOf(name);
    if (existingNames.any((existing) => keyOf(existing) == key)) {
      return Err(ValidationFailure('You already have a watchlist called "$name"'));
    }
    return Ok(name);
  }

  static String keyOf(String name) => name.trim().toLowerCase();
}
