import 'package:trade/features/watchlist/domain/entities/stock.dart';

enum WatchlistStatus { initial, loading, success, failure }

const _watchlistNoValue = Object();

class WatchlistState {
  final WatchlistStatus status;
  final List<Stock> stocks;
  final String? errorMessage;

  WatchlistState({
    required this.status,
    required List<Stock> stocks,
    this.errorMessage,
  }) : stocks = List.unmodifiable(stocks);

  factory WatchlistState.initial() {
    return WatchlistState(
      status: WatchlistStatus.initial,
      stocks: [],
    );
  }

  WatchlistState copyWith({
    WatchlistStatus? status,
    List<Stock>? stocks,
    Object? errorMessage = _watchlistNoValue,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      stocks: stocks ?? this.stocks,
      errorMessage: identical(errorMessage, _watchlistNoValue)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }
}
