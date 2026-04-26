import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade/features/watchlist/domain/usecases/load_watchlist_use_case.dart';
import 'package:trade/features/watchlist/domain/usecases/reorder_stocks_use_case.dart';

import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final LoadWatchlistUseCase loadWatchlistUseCase;
  final ReorderStocksUseCase reorderStocksUseCase;

  WatchlistBloc({
    required this.loadWatchlistUseCase,
    required this.reorderStocksUseCase,
  }) : super(WatchlistState.initial()) {
    on<WatchlistRequested>(_onWatchlistRequested);
    on<WatchlistReordered>(_onReordered);
  }

  Future<void> _onWatchlistRequested(
    WatchlistRequested event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(
      state.copyWith(
        status: WatchlistStatus.loading,
        errorMessage: null,
      ),
    );

    try {
      final stocks = await loadWatchlistUseCase();
      emit(
        state.copyWith(
          status: WatchlistStatus.success,
          stocks: stocks,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: WatchlistStatus.failure,
          errorMessage: 'Unable to load the watchlist.',
        ),
      );
    }
  }

  void _onReordered(
    WatchlistReordered event,
    Emitter<WatchlistState> emit,
  ) {
    if (state.status != WatchlistStatus.success) {
      return;
    }

    final updatedStocks = reorderStocksUseCase(
      stocks: state.stocks,
      oldIndex: event.oldIndex,
      newIndex: event.newIndex,
    );

    emit(
      state.copyWith(
        status: WatchlistStatus.success,
        stocks: updatedStocks,
      ),
    );
  }
}
