import 'package:trade/features/watchlist/domain/entities/stock.dart';

abstract class WatchlistRepository {
  Future<List<Stock>> fetchWatchlist();
  List<Stock> reorderStocks({
    required List<Stock> stocks,
    required int oldIndex,
    required int newIndex,
  });
}
