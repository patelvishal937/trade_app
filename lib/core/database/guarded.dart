import '../error/failure.dart';
import '../error/result.dart';

/// Runs a storage operation and turns any database exception into a
/// [StorageFailure] the UI can show, instead of letting it crash a screen.
Future<Result<T>> guarded<T>(
  Future<T> Function() body, {
  String message = "Couldn't save your change. Try again.",
}) async {
  try {
    return Ok(await body());
  } on Exception catch (error) {
    return Err(StorageFailure(message, error));
  }
}
