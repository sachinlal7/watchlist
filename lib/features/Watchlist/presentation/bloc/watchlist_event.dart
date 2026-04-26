sealed class WatchlistEvent {
  const WatchlistEvent();
}

final class WatchlistRequested extends WatchlistEvent {
  const WatchlistRequested();
}

final class WatchlistReordered extends WatchlistEvent {
  final int oldIndex;
  final int newIndex;

  const WatchlistReordered({
    required this.oldIndex,
    required this.newIndex,
  });
}
