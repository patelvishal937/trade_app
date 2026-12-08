import '../../../core/error/result.dart';
import 'watchlist.dart';

abstract interface class WatchlistRepository {
  Stream<List<Watchlist>> watchAll();

  Future<List<Watchlist>> getAll();

  Future<Result<Watchlist>> create(String name);

  Future<Result<void>> rename(int id, String name);

  Future<Result<void>> delete(int id);

  Future<Result<void>> addSymbol(int watchlistId, String symbol);

  Future<Result<void>> removeSymbol(int watchlistId, String symbol);

  Future<Result<void>> reorder(int watchlistId, List<String> orderedSymbols);
}
