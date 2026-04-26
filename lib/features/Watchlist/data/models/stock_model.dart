import 'package:trade/features/watchlist/domain/entities/stock.dart';

class StockModel extends Stock {
  const StockModel({
    required super.symbol,
    required super.name,
    required super.exchange,
    required super.instrumentType,
    required super.sector,
    required super.price,
    required super.changePercentage,
  });

  factory StockModel.fromJson(Map<String, dynamic> json) {
    return StockModel(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      exchange: json['exchange'] as String,
      instrumentType: json['instrumentType'] as String,
      sector: json['sector'] as String,
      price: (json['price'] as num).toDouble(),
      changePercentage: (json['changePercentage'] as num).toDouble(),
    );
  }
}
