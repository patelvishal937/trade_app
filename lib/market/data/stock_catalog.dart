import '../../core/money/money.dart';
import '../domain/stock.dart';

/// The ten instruments the app trades, with their previous closing prices.
abstract final class StockCatalog {
  static const List<Stock> stocks = [
    Stock(symbol: 'RELIANCE', name: 'Reliance Industries'),
    Stock(symbol: 'TCS', name: 'Tata Consultancy Services'),
    Stock(symbol: 'INFY', name: 'Infosys'),
    Stock(symbol: 'HDFCBANK', name: 'HDFC Bank'),
    Stock(symbol: 'ICICIBANK', name: 'ICICI Bank'),
    Stock(symbol: 'SBIN', name: 'State Bank of India'),
    Stock(symbol: 'ITC', name: 'ITC'),
    Stock(symbol: 'LT', name: 'Larsen & Toubro'),
    Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel'),
    Stock(symbol: 'AXISBANK', name: 'Axis Bank'),
  ];

  static final Map<String, Money> previousClose = {
    'RELIANCE': Money.rupees('2950.00'),
    'TCS': Money.rupees('4100.00'),
    'INFY': Money.rupees('1850.00'),
    'HDFCBANK': Money.rupees('1700.00'),
    'ICICIBANK': Money.rupees('1250.00'),
    'SBIN': Money.rupees('820.00'),
    'ITC': Money.rupees('470.00'),
    'LT': Money.rupees('3600.00'),
    'BHARTIARTL': Money.rupees('1600.00'),
    'AXISBANK': Money.rupees('1150.00'),
  };

  static final Map<String, Stock> _bySymbol = {for (final s in stocks) s.symbol: s};

  static Set<String> get symbols => _bySymbol.keys.toSet();

  static bool contains(String symbol) => _bySymbol.containsKey(symbol);

  static Stock? bySymbol(String symbol) => _bySymbol[symbol];

  /// Company name for display, falling back to the symbol itself.
  static String nameOf(String symbol) => _bySymbol[symbol]?.name ?? symbol;
}
