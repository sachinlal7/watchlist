import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade/features/watchlist/data/data_sources/watchlist_data_source.dart';
import 'package:trade/features/watchlist/data/repositories/watchlist_repository_impl.dart';
import 'package:trade/features/watchlist/domain/usecases/load_watchlist_use_case.dart';
import 'package:trade/features/watchlist/domain/usecases/reorder_stocks_use_case.dart';
import 'package:trade/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'package:trade/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:trade/features/watchlist/presentation/pages/watchlist_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dataSource = WatchlistLocalDataSource();
    final repository = WatchlistRepositoryImpl(dataSource);
    final loadWatchlistUseCase = LoadWatchlistUseCase(repository);
    final reorderUseCase = ReorderStocksUseCase(repository);

    return MaterialApp(
      title: 'Trade Watchlist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F7FB),
          foregroundColor: Color(0xFF111827),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: BlocProvider(
        create: (_) => WatchlistBloc(
          loadWatchlistUseCase: loadWatchlistUseCase,
          reorderStocksUseCase: reorderUseCase,
        )..add(const WatchlistRequested()),
        child: const WatchlistScreen(),
      ),
    );
  }
}
