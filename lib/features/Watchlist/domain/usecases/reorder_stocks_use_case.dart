import 'package:trade/features/watchlist/domain/entities/stock.dart';
import 'package:trade/features/watchlist/domain/repositories/watchlist_repository.dart';

class ReorderStocksUseCase {
  final WatchlistRepository repository;

  const ReorderStocksUseCase(this.repository);

  List<Stock> call({
    required List<Stock> stocks,
    required int oldIndex,
    required int newIndex,
  }) {
    if (oldIndex == newIndex) {
      return List<Stock>.unmodifiable(stocks);
    }

    return repository.reorderStocks(
      stocks: stocks,
      oldIndex: oldIndex,
      newIndex: newIndex,
    );
  }
}
