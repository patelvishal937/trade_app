import '../../../core/error/result.dart';
import 'watchlist.dart';

abstract interface class WatchlistRepository {
  /// All watchlists in creation order, each with its symbols in display order.
  Stream<List<Watchlist>> watchAll();

  Future<List<Watchlist>> getAll();

  Future<Result<Watchlist>> create(String name);

  Future<Result<void>> rename(int id, String name);

  /// Deletes the watchlist and its items.
  Future<Result<void>> delete(int id);

  /// Appends [symbol] to the end of the watchlist. Adding a symbol that is
  /// already there does nothing.
  Future<Result<void>> addSymbol(int watchlistId, String symbol);

  Future<Result<void>> removeSymbol(int watchlistId, String symbol);

  /// Persists a new display order.
  Future<Result<void>> reorder(int watchlistId, List<String> orderedSymbols);
}
