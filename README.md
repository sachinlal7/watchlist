# Trade Watchlist

A Flutter application that displays a stock watchlist with drag-to-reorder functionality, search, category tabs, and live-style price tiles — built with Clean Architecture and the BLoC pattern.

---

## Features

- **Drag-to-reorder** — long-press the drag handle on any stock tile to reorder; a smooth scale + shadow animation lifts the tile as it's dragged
- **Search** — filters the visible stock list in real time
- **Category tabs** — Core, Gainers, Banking tabs backed by each stock's `sector` field
- **Sort options** — Custom (manual order), Price High, Movers, Alphabetical
- **Market overview** — header section summarising market conditions
- **Hero header** — branded top banner
- **Error & loading states** — full error screen with retry, loading spinner, empty state
- **Bottom navigation** — placeholder tabs for Markets, Portfolio, Profile

---

## Architecture

The project follows **Clean Architecture** divided into three layers:

```
Presentation  →  Domain  →  Data
```

| Layer | Responsibility |
|---|---|
| **Presentation** | Widgets, BLoC (events/state), pages |
| **Domain** | Entities, repository contracts, use cases |
| **Data** | Models, repository implementations, data sources |

Dependencies only flow inward: Presentation depends on Domain; Data implements Domain contracts. Domain has zero Flutter or package imports.

---

## Project Structure

```
lib/
├── main.dart                          # App entry point, DI wiring
└── features/
    └── Watchlist/
        ├── data/
        │   ├── data_sources/
        │   │   └── watchlist_data_source.dart   # Local mock data (8 NSE stocks)
        │   ├── models/
        │   │   └── stock_model.dart              # JSON-serialisable DTO
        │   └── repositories/
        │       └── watchlist_repository_impl.dart
        ├── domain/
        │   ├── entities/
        │   │   └── stock.dart                   # Pure Dart entity
        │   ├── repositories/
        │   │   └── watchlist_repository.dart    # Abstract contract
        │   └── usecases/
        │       ├── load_watchlist_use_case.dart
        │       └── reorder_stocks_use_case.dart
        └── presentation/
            ├── bloc/
            │   ├── watchlist_bloc.dart
            │   ├── watchlist_event.dart
            │   └── watchlist_state.dart
            ├── pages/
            │   └── watchlist_screen.dart
            └── widgets/
                └── stock_tile.dart
```

---

## State Management — BLoC

**Events**

| Event | Trigger |
|---|---|
| `WatchlistRequested` | App start / Retry button |
| `ReorderStocksEvent(oldIndex, newIndex)` | User drags a tile to a new position |

**States** — represented by `WatchlistState` with a `WatchlistStatus` enum:

| Status | Meaning |
|---|---|
| `initial` | Before the first load |
| `loading` | Async fetch in progress |
| `success` | Stocks loaded and ready |
| `failure` | Error with optional message |

---

## Reorder Animation Approach

`ReorderableListView.builder` provides the list structure. The drag animation is enhanced via `proxyDecorator`:

```dart
proxyDecorator: (child, index, animation) {
  return AnimatedBuilder(
    animation: animation,           // 0.0 → 1.0 on pick-up
    builder: (context, child) {
      final animValue = Curves.easeInOut.transform(animation.value);
      final scale     = lerpDouble(1.0, 1.05, animValue)!;  // tile grows 5 %
      final elevation = lerpDouble(0.0, 10.0, animValue)!;  // shadow lifts
      return Transform.scale(
        scale: scale,
        child: Material(
          elevation: elevation,
          color: Colors.transparent,
          shadowColor: Colors.black38,
          borderRadius: BorderRadius.circular(12),
          child: child,
        ),
      );
    },
    child: child,
  );
},
```

Key points:
- `animation` is provided by Flutter and runs from `0 → 1` when the user picks up a tile and reverses on drop — no `AnimationController` needed
- `Curves.easeInOut` makes the pick-up and landing feel natural
- The surrounding tiles slide into their new positions automatically via `ReorderableListView`'s built-in implicit animation

Reordering only works when the sort is **Custom**, the active tab is **All (Core)**, and the search field is empty — otherwise the list is read-only and the drag handle is hidden.

---

## Data Layer

`WatchlistLocalDataSource` returns a hard-coded list of eight NSE equity stocks (RELIANCE, HDFCBANK, ASIANPAINT, INFY, ICICIBANK, TITAN, BAJFINANCE, TCS). Replacing it with an API call only requires implementing a new data source and swapping the binding in `main.dart` — no changes to Domain or Presentation.

---

## Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_bloc` | ^9.1.1 | BLoC state management |
| `bloc` | ^9.2.0 | Core BLoC primitives |

---

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run on a connected device or simulator
flutter run
```

Requires Flutter SDK `^3.11.1` and Dart `^3.11.1`.
