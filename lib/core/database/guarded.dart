import '../error/failure.dart';
import '../error/result.dart';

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
