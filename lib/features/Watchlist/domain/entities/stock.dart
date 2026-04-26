class Stock {
  final String symbol;
  final String name;
  final String exchange;
  final String instrumentType;
  final String sector;
  final double price;
  final double changePercentage;

  const Stock({
    required this.symbol,
    required this.name,
    required this.exchange,
    required this.instrumentType,
    required this.sector,
    required this.price,
    required this.changePercentage,
  });

  bool get isPositive => changePercentage >= 0;
}
