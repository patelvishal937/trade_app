import '../../../core/error/result.dart';
import 'watchlist.dart';
import 'watchlist_name.dart';
import 'watchlist_repository.dart';

/// Creates a watchlist after validating its name.
class CreateWatchlist {
  CreateWatchlist(this._repository);

  final WatchlistRepository _repository;

  Future<Result<Watchlist>> call(String name) async {
    final existing = await _repository.getAll();
    final validated = WatchlistName.validate(name, existingNames: existing.map((w) => w.name));
    return switch (validated) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => _repository.create(value),
    };
  }
}

/// Renames a watchlist after validating the new name. Keeping the current
/// name, or changing only its case, is allowed.
class RenameWatchlist {
  RenameWatchlist(this._repository);

  final WatchlistRepository _repository;

  Future<Result<void>> call(int id, String name) async {
    final others = (await _repository.getAll()).where((w) => w.id != id);
    final validated = WatchlistName.validate(name, existingNames: others.map((w) => w.name));
    return switch (validated) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => _repository.rename(id, value),
    };
  }
}
