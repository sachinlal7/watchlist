import 'package:trade/features/watchlist/data/models/stock_model.dart';

class WatchlistLocalDataSource {
  Future<List<StockModel>> fetchWatchlist() async {
    return const [
      StockModel(
        symbol: "RELIANCE",
        name: "Reliance Industries",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Core",
        price: 1374.10,
        changePercentage: -0.32,
      ),
      StockModel(
        symbol: "HDFCBANK",
        name: "HDFC Bank",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Banking",
        price: 966.85,
        changePercentage: 0.09,
      ),
      StockModel(
        symbol: "ASIANPAINT",
        name: "Asian Paints",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Core",
        price: 2537.40,
        changePercentage: 0.26,
      ),
      StockModel(
        symbol: "INFY",
        name: "Infosys",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Gainers",
        price: 1418.65,
        changePercentage: 1.14,
      ),
      StockModel(
        symbol: "ICICIBANK",
        name: "ICICI Bank",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Banking",
        price: 1212.35,
        changePercentage: -0.41,
      ),
      StockModel(
        symbol: "TITAN",
        name: "Titan Company",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Core",
        price: 3678.80,
        changePercentage: 0.72,
      ),
      StockModel(
        symbol: "BAJFINANCE",
        name: "Bajaj Finance",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Gainers",
        price: 7124.55,
        changePercentage: 1.88,
      ),
      StockModel(
        symbol: "TCS",
        name: "Tata Consultancy Services",
        exchange: "NSE",
        instrumentType: "EQ",
        sector: "Core",
        price: 3891.20,
        changePercentage: -0.57,
      ),
    ];
  }
}
