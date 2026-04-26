import 'package:trade/features/watchlist/domain/entities/stock.dart';
import 'package:trade/features/watchlist/domain/repositories/watchlist_repository.dart';

class LoadWatchlistUseCase {
  final WatchlistRepository repository;

  const LoadWatchlistUseCase(this.repository);

  Future<List<Stock>> call() {
    return repository.fetchWatchlist();
  }
}
