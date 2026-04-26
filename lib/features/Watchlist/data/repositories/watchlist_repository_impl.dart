
import 'package:trade/features/watchlist/data/data_sources/watchlist_data_source.dart';
import 'package:trade/features/watchlist/domain/entities/stock.dart';
import 'package:trade/features/watchlist/domain/repositories/watchlist_repository.dart';

class WatchlistRepositoryImpl implements WatchlistRepository {
  final WatchlistLocalDataSource dataSource;

  WatchlistRepositoryImpl(this.dataSource);

  @override
  Future<List<Stock>> fetchWatchlist() {
    return dataSource.fetchWatchlist();
  }

  @override
  List<Stock> reorderStocks({
    required List<Stock> stocks,
    required int oldIndex,
    required int newIndex,
  }) {
    if (oldIndex < 0 ||
        newIndex < 0 ||
        oldIndex >= stocks.length ||
        newIndex >= stocks.length) {
      return List<Stock>.unmodifiable(stocks);
    }

    final updated = List<Stock>.from(stocks);

    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);

    return List<Stock>.unmodifiable(updated);
  }
}
