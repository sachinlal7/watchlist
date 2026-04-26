import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade/features/watchlist/domain/entities/stock.dart';

import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';
import '../widgets/stock_tile.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const WatchlistView(),
      bottomNavigationBar: NavigationBar(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD1FAE5),
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Watchlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart_outlined),
            selectedIcon: Icon(Icons.candlestick_chart),
            label: 'Markets',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Portfolio',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class WatchlistView extends StatefulWidget {
  const WatchlistView({super.key});

  @override
  State<WatchlistView> createState() => _WatchlistViewState();
}

enum WatchlistSort { custom, priceHigh, movers, alphabetical }

class _WatchlistViewState extends State<WatchlistView> {
  final _searchController = TextEditingController();
  int _selectedTabIndex = 0;
  WatchlistSort _sort = WatchlistSort.custom;

  final _tabs = const ['Core', 'Gainers', 'Banking'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        if (state.status == WatchlistStatus.loading ||
            state.status == WatchlistStatus.initial) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state.status == WatchlistStatus.failure) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 34,
                    color: Color(0xFFDC2626),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage ?? 'Something went wrong.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      context.read<WatchlistBloc>().add(
                        const WatchlistRequested(),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state.stocks.isEmpty) {
          return const Center(
            child: Text("No stocks available"),
          );
        }

        final filteredStocks = _applyFilters(state.stocks);
        final canReorder =
            _sort == WatchlistSort.custom &&
            _selectedTabIndex == 0 &&
            _searchController.text.trim().isEmpty;

        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _HeroHeader(),
                            const SizedBox(height: 18),
                            const _MarketOverview(),
                            const SizedBox(height: 18),
                            TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Search stocks or sectors',
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: Color(0xFF6B7280),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 38,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemBuilder: (context, index) {
                                  final selected = index == _selectedTabIndex;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedTabIndex = index;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? const Color(0xFF111827)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: selected
                                              ? const Color(0xFF111827)
                                              : const Color(0xFFE5E7EB),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          _tabs[index],
                                          style: TextStyle(
                                            color: selected
                                                ? Colors.white
                                                : const Color(0xFF6B7280),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 10),
                                itemCount: _tabs.length,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                _SortButton(
                                  selectedSort: _sort,
                                  onSelected: (value) {
                                    setState(() {
                                      _sort = value;
                                    });
                                  },
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${filteredStocks.length} instruments',
                                  style: const TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _ReorderHint(canReorder: canReorder),
                            const SizedBox(height: 18),
                          ],
                        ),
                      ),
                    ),
                    if (canReorder)
                      SliverReorderableList(
                        itemCount: filteredStocks.length,
                        proxyDecorator: (child, index, animation) {
                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              final animValue = Curves.easeInOut.transform(
                                animation.value,
                              );
                              final scale =
                                  lerpDouble(1.0, 1.02, animValue)!;
                              return Transform.scale(
                                scale: scale,
                                child: Material(
                                  color: Colors.transparent,
                                  child: child,
                                ),
                              );
                            },
                            child: child,
                          );
                        },
                        onReorder: (oldIndex, newIndex) {
                          if (newIndex > oldIndex) {
                            newIndex = newIndex - 1;
                          }

                          context.read<WatchlistBloc>().add(
                            WatchlistReordered(
                              oldIndex: oldIndex,
                              newIndex: newIndex,
                            ),
                          );
                        },
                        itemBuilder: (context, index) {
                          final stock = filteredStocks[index];
                          return StockTile(
                            key: ValueKey(stock.symbol),
                            stock: stock,
                            index: index,
                          );
                        },
                      )
                    else
                      SliverList.builder(
                        itemCount: filteredStocks.length,
                        itemBuilder: (context, index) {
                          final stock = filteredStocks[index];
                          return IgnorePointer(
                            child: StockTile(
                              key: ValueKey(stock.symbol),
                              stock: stock,
                              index: index,
                            ),
                          );
                        },
                      ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Stock> _applyFilters(List<Stock> stocks) {
    var results = List<Stock>.of(stocks);
    final query = _searchController.text.trim().toLowerCase();

    if (_selectedTabIndex == 1) {
      results = results
          .where((stock) => stock.sector == 'Gainers' || stock.isPositive)
          .toList();
    } else if (_selectedTabIndex == 2) {
      results = results
          .where((stock) => stock.sector == 'Banking')
          .toList();
    }

    if (query.isNotEmpty) {
      results = results
          .where(
            (stock) =>
                stock.symbol.toLowerCase().contains(query) ||
                stock.name.toLowerCase().contains(query),
          )
          .toList();
    }

    switch (_sort) {
      case WatchlistSort.custom:
        return results;
      case WatchlistSort.priceHigh:
        results.sort((a, b) => b.price.compareTo(a.price));
        return results;
      case WatchlistSort.movers:
        results.sort(
          (a, b) => b.changePercentage.abs().compareTo(
            a.changePercentage.abs(),
          ),
        );
        return results;
      case WatchlistSort.alphabetical:
        results.sort((a, b) => a.symbol.compareTo(b.symbol));
        return results;
    }
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF134E4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Watchlist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Track leaders, scan momentum, and reorder your conviction list.',
                  style: TextStyle(
                    color: Color(0xFFD1FAE5),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.show_chart_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketOverview extends StatelessWidget {
  const _MarketOverview();

  @override
  Widget build(BuildContext context) {
    const cards = [
      ('NIFTY 50', '24,268.95', '+0.84%'),
      ('SENSEX', '79,412.33', '+0.72%'),
      ('BANK NIFTY', '54,170.15', '-0.03%'),
    ];

    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final card = cards[index];
          final positive = card.$3.startsWith('+');
          return Container(
            width: 176,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  card.$1,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  card.$2,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  card.$3,
                  style: TextStyle(
                    color: positive
                        ? const Color(0xFF15803D)
                        : const Color(0xFFDC2626),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemCount: cards.length,
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  final WatchlistSort selectedSort;
  final ValueChanged<WatchlistSort> onSelected;

  const _SortButton({
    required this.selectedSort,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<WatchlistSort>(
      onSelected: onSelected,
      color: Colors.white,
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: WatchlistSort.custom,
          child: Text('Manual order'),
        ),
        PopupMenuItem(
          value: WatchlistSort.priceHigh,
          child: Text('Price: high to low'),
        ),
        PopupMenuItem(
          value: WatchlistSort.movers,
          child: Text('Biggest movers'),
        ),
        PopupMenuItem(
          value: WatchlistSort.alphabetical,
          child: Text('Alphabetical'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.tune_rounded,
              size: 18,
              color: Color(0xFF374151),
            ),
            const SizedBox(width: 8),
            Text(
              _label(selectedSort),
              style: const TextStyle(
                color: Color(0xFF111827),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _label(WatchlistSort sort) {
    switch (sort) {
      case WatchlistSort.custom:
        return 'Sort';
      case WatchlistSort.priceHigh:
        return 'Price';
      case WatchlistSort.movers:
        return 'Movers';
      case WatchlistSort.alphabetical:
        return 'A-Z';
    }
  }
}

class _ReorderHint extends StatelessWidget {
  final bool canReorder;

  const _ReorderHint({required this.canReorder});

  @override
  Widget build(BuildContext context) {
    final background = canReorder
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFFFBEB);
    final border = canReorder
        ? const Color(0xFFA7F3D0)
        : const Color(0xFFFDE68A);
    final iconColor = canReorder
        ? const Color(0xFF047857)
        : const Color(0xFFB45309);
    final title = canReorder ? 'Reorder list is active' : 'Reorder is paused';
    final subtitle = canReorder
        ? 'Press and hold a card, then drag it up or down to change the watchlist order.'
        : 'Clear search, switch back to Core, and set Sort to manual order to reorder items.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.swap_vert_rounded, color: iconColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: iconColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF4B5563),
                    height: 1.35,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
