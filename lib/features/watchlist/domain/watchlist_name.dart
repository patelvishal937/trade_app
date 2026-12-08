import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';

/// Rules for a watchlist name, shared by create and rename.
abstract final class WatchlistName {
  static const int maxLength = 30;

  /// Trims and collapses spaces, then checks the name is non-empty, short
  /// enough and not already used (case-insensitive).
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

  /// The form used for uniqueness: case-insensitive.
  static String keyOf(String name) => name.trim().toLowerCase();
}
