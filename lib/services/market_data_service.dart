import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class MarketDataService {
  static const String _yahooBaseUrl = 'https://query1.finance.yahoo.com/v8/finance/chart';
  static const String _corsProxy = 'https://corsproxy.io/?';
  static const String _polygonBaseUrl = 'https://api.polygon.io/v2/aggs/ticker';
  
  // Cache for price data (5 second cache)
  final Map<String, _CachedPrice> _priceCache = {};
  final Map<String, List<double>> _priceHistory = {};
  static const Duration _cacheDuration = Duration(seconds: 5);
  
  // Real-time price updates
  Timer? _updateTimer;
  final _priceController = StreamController<Map<String, PriceData>>.broadcast();
  
  Stream<Map<String, PriceData>> get priceStream => _priceController.stream;

  Future<PriceData?> fetchPrice(String symbol) async {
    // Check cache first
    final cached = _priceCache[symbol];
    if (cached != null && !cached.isExpired) {
      return cached.data;
    }

    print('🔍 Fetching real data for $symbol');

    // For crypto symbols, Yahoo Finance works best
    if (symbol.contains('-USD')) {
      final yahooData = await _fetchFromYahoo(symbol);
      if (yahooData != null) {
        _cachePrice(symbol, yahooData);
        _updatePriceHistory(symbol, yahooData.price);
        return yahooData;
      }
    }

    // Try multiple sources for stocks
    final sources = [
      _fetchFromYahoo,
      _fetchFromFinancialModelingPrep,
      _fetchFromAlphaVantage,
      _fetchFromPolygon,
    ];

    for (final fetchFunction in sources) {
      final data = await fetchFunction(symbol);
      if (data != null) {
        _cachePrice(symbol, data);
        _updatePriceHistory(symbol, data.price);
        return data;
      }
    }

    // FALLBACK: Use simulated data for development (especially web builds with CORS issues)
    print('❌ All APIs failed for $symbol');
    print('⚠️ Using simulated data for development/testing');
    final simulatedData = _generateSimulatedPrice(symbol);
    _cachePrice(symbol, simulatedData);
    _updatePriceHistory(symbol, simulatedData.price);
    return simulatedData;
  }

  // Generate realistic simulated prices for development
  PriceData _generateSimulatedPrice(String symbol) {
    final basePrice = _getBasePrice(symbol);
    final random = Random();
    
    // Add realistic variation (±0.5% to ±2%)
    final variationPercent = (random.nextDouble() - 0.5) * 0.04; // -2% to +2%
    final variation = basePrice * variationPercent;
    final price = basePrice + variation;
    
    print('💡 Simulated price for $symbol: \$${price.toStringAsFixed(2)} (base: \$${basePrice.toStringAsFixed(2)}, variation: ${(variationPercent * 100).toStringAsFixed(2)}%)');
    
    return PriceData(
      symbol: symbol,
      price: price,
      timestamp: DateTime.now(),
      isLiveData: false, // Mark as simulated
    );
  }

  // Base prices for crypto symbols (realistic market prices)
  double _getBasePrice(String symbol) {
    // Use last known price if available
    final history = _priceHistory[symbol];
    if (history != null && history.isNotEmpty) {
      return history.last;
    }
    
    // Default base prices (approximate market prices)
    const basePrices = {
      'BTC-USD': 45000.0,
      'ETH-USD': 2400.0,
      'SOL-USD': 120.0,
      'AVAX-USD': 35.0,
      'MATIC-USD': 0.85,
      'LINK-USD': 15.0,
      'UNI-USD': 8.0,
      'BNB-USD': 320.0,
      'XRP-USD': 0.55,
      'ADA-USD': 0.45,
      'DOT-USD': 7.5,
      'DOGE-USD': 0.08,
      'SHIB-USD': 0.00001,
    };
    
    return basePrices[symbol] ?? 100.0;
  }

  Future<PriceData?> _fetchFromYahoo(String symbol) async {
    try {
      // Use CORS proxy for web builds
      String url;
      if (kIsWeb) {
        // For web, use CORS proxy with properly encoded URL
        final targetUrl = '$_yahooBaseUrl/$symbol?interval=1m&range=1d';
        url = '$_corsProxy${Uri.encodeComponent(targetUrl)}';
        print('🌐 Web build - using CORS proxy: $url');
      } else {
        url = '$_yahooBaseUrl/$symbol?interval=1m&range=1d';
        print('📱 Native build - direct API call: $url');
      }
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        print('✅ Yahoo API response received for $symbol (${response.body.length} bytes)');
        final data = json.decode(response.body);
        
        if (data['chart'] == null || data['chart']['result'] == null) {
          print('⚠️ Invalid response structure for $symbol');
          return null;
        }

        final result = data['chart']['result'][0];
        final meta = result['meta'];
        
        // Try to get the most recent price
        double? currentPrice;
        
        // Try regularMarketPrice first
        if (meta['regularMarketPrice'] != null) {
          currentPrice = (meta['regularMarketPrice'] as num).toDouble();
        }
        
        // Try previousClose as fallback
        if (currentPrice == null && meta['previousClose'] != null) {
          currentPrice = (meta['previousClose'] as num).toDouble();
        }
        
        // Try quote data
        if (currentPrice == null && result['indicators'] != null) {
          final quote = result['indicators']['quote']?[0];
          if (quote != null && quote['close'] != null) {
            final closes = quote['close'] as List;
            // Get last non-null close price
            for (var i = closes.length - 1; i >= 0; i--) {
              if (closes[i] != null) {
                currentPrice = (closes[i] as num).toDouble();
                break;
              }
            }
          }
        }

        if (currentPrice != null && currentPrice > 0) {
          print('✅ Yahoo Finance: $symbol = \$${currentPrice.toStringAsFixed(2)}');
          return PriceData(
            symbol: symbol,
            price: currentPrice,
            timestamp: DateTime.now(),
            isLiveData: true,
          );
        }
      }
    } catch (e) {
      // Silent fail, try next source
    }
    
    return null;
  }

  Future<PriceData?> _fetchFromFinancialModelingPrep(String symbol) async {
    try {
      // Free tier, no API key needed for quote endpoint
      final url = 'https://financialmodelingprep.com/api/v3/quote-short/$symbol';
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          final quote = data[0];
          final price = (quote['price'] as num?)?.toDouble();
          
          if (price != null && price > 0) {
            print('✅ FMP: $symbol = \$${price.toStringAsFixed(2)}');
            return PriceData(
              symbol: symbol,
              price: price,
              timestamp: DateTime.now(),
              isLiveData: true,
            );
          }
        }
      }
    } catch (e) {
      // Silent fail, try next source
    }
    
    return null;
  }

  Future<PriceData?> _fetchFromAlphaVantage(String symbol) async {
    try {
      // Free tier with demo key
      final url = 'https://www.alphavantage.co/query?function=GLOBAL_QUOTE&symbol=$symbol&apikey=demo';
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Global Quote'] != null) {
          final quote = data['Global Quote'];
          final priceStr = quote['05. price'];
          if (priceStr != null) {
            final price = double.tryParse(priceStr.toString());
            if (price != null && price > 0) {
              print('✅ Alpha Vantage: $symbol = \$${price.toStringAsFixed(2)}');
              return PriceData(
                symbol: symbol,
                price: price,
                timestamp: DateTime.now(),
                isLiveData: true,
              );
            }
          }
        }
      }
    } catch (e) {
      // Silent fail, try next source
    }
    
    return null;
  }

  Future<PriceData?> _fetchFromPolygon(String symbol) async {
    try {
      // Polygon.io free tier - previous day's data
      final url = '$_polygonBaseUrl/$symbol/prev?adjusted=true';
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'User-Agent': 'Mozilla/5.0'},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['results'] != null && (data['results'] as List).isNotEmpty) {
          final result = data['results'][0];
          final closePrice = (result['c'] as num).toDouble();
          
          if (closePrice > 0) {
            print('✅ Polygon.io: $symbol = \$${closePrice.toStringAsFixed(2)}');
            return PriceData(
              symbol: symbol,
              price: closePrice,
              timestamp: DateTime.now(),
              isLiveData: true,
            );
          }
        }
      }
    } catch (e) {
      // Silent fail
    }
    
    return null;
  }

  // Check if symbol is crypto
  bool isCryptoSymbol(String symbol) {
    return symbol.contains('-USD') || symbol.contains('-USDT');
  }

  // Get market type for display
  String getMarketType(List<String> symbols) {
    if (symbols.isEmpty) return 'Market';
    return symbols.first.contains('-USD') ? 'Crypto Market (24/7)' : 'Stock Market';
  }

  void _cachePrice(String symbol, PriceData data) {
    _priceCache[symbol] = _CachedPrice(
      data: data,
      cachedAt: DateTime.now(),
    );
  }

  void _updatePriceHistory(String symbol, double price) {
    _priceHistory.putIfAbsent(symbol, () => []);
    _priceHistory[symbol]!.add(price);
    
    // Keep last 50 prices for technical indicators
    if (_priceHistory[symbol]!.length > 50) {
      _priceHistory[symbol]!.removeAt(0);
    }
  }

  List<double> getPriceHistory(String symbol) {
    return _priceHistory[symbol] ?? [];
  }

  // Calculate Simple Moving Average
  double? calculateSMA(String symbol, int period) {
    final history = getPriceHistory(symbol);
    if (history.length < period) return null;
    
    final recentPrices = history.sublist(history.length - period);
    return recentPrices.reduce((a, b) => a + b) / period;
  }

  // Calculate RSI (Relative Strength Index)
  double? calculateRSI(String symbol, int period) {
    final history = getPriceHistory(symbol);
    if (history.length < period + 1) return null;
    
    double gains = 0;
    double losses = 0;
    
    for (int i = history.length - period; i < history.length; i++) {
      final change = history[i] - history[i - 1];
      if (change > 0) {
        gains += change;
      } else {
        losses += change.abs();
      }
    }
    
    if (losses == 0) return 100;
    
    final avgGain = gains / period;
    final avgLoss = losses / period;
    final rs = avgGain / avgLoss;
    
    return 100 - (100 / (1 + rs));
  }

  // Get data source status
  Map<String, dynamic> getDataSourceStatus() {
    final liveDataCount = _priceCache.values.where((c) => c.data.isLiveData).length;
    final totalCached = _priceCache.length;
    
    return {
      'totalSymbols': totalCached,
      'liveDataSymbols': liveDataCount,
      'cacheSize': _priceCache.length,
      'isWeb': kIsWeb,
      'usingCorsProxy': kIsWeb,
    };
  }

  void startRealTimeUpdates(List<String> symbols) {
    _updateTimer?.cancel();
    
    print('🔄 Starting real-time updates for symbols: ${symbols.join(', ')}');
    
    // Fetch initial prices immediately
    Future.delayed(Duration.zero, () async {
      print('📡 Fetching initial prices...');
      final updates = <String, PriceData>{};
      for (final symbol in symbols) {
        print('Fetching price for $symbol...');
        final priceData = await fetchPrice(symbol);
        if (priceData != null) {
          updates[symbol] = priceData;
          print('✅ Price received: $symbol = \$${priceData.price.toStringAsFixed(2)} at ${priceData.timestamp}');
        } else {
          print('❌ Failed to fetch price for $symbol');
        }
      }
      if (updates.isNotEmpty) {
        print('📊 Broadcasting ${updates.length} initial price updates');
        _priceController.add(updates);
      }
    });
    
    // Update every 5 seconds - FORCE FRESH DATA by clearing cache
    _updateTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      print('\n⏰ [${DateTime.now().toIso8601String()}] Timer tick - fetching fresh prices...');
      final updates = <String, PriceData>{};
      
      for (final symbol in symbols) {
        // Clear cache to force fresh fetch
        _priceCache.remove(symbol);
        
        final priceData = await fetchPrice(symbol);
        if (priceData != null) {
          updates[symbol] = priceData;
          print('💰 Price update: $symbol = \$${priceData.price.toStringAsFixed(2)}');
        } else {
          print('⚠️ No data available for $symbol');
        }
      }
      
      if (updates.isNotEmpty) {
        print('📊 Broadcasting ${updates.length} price updates to listeners');
        _priceController.add(updates);
        print('✅ State refreshed, UI should update');
      } else {
        print('⚠️ No price updates available');
      }
    });
  }

  void stopRealTimeUpdates() {
    _updateTimer?.cancel();
  }

  void dispose() {
    _updateTimer?.cancel();
    _priceController.close();
  }

  // Fetch historical OHLC data for backtest
  Future<List<Map<String, dynamic>>> fetchHistoricalData(String symbol, {int days = 30}) async {
    print('📊 Fetching $days days historical data for $symbol');
    
    try {
      String url;
      if (kIsWeb) {
        final targetUrl = '$_yahooBaseUrl/$symbol?interval=1d&range=1mo';
        url = '$_corsProxy${Uri.encodeComponent(targetUrl)}';
      } else {
        url = '$_yahooBaseUrl/$symbol?interval=1d&range=1mo';
      }
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'Mozilla/5.0',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['chart'] == null || data['chart']['result'] == null) {
          print('⚠️ Invalid historical data structure');
          return _generateSimulatedHistoricalData(symbol, days);
        }

        final result = data['chart']['result'][0];
        final timestamps = result['timestamp'] as List?;
        final indicators = result['indicators'];
        final quote = indicators?['quote']?[0];
        
        if (timestamps == null || quote == null) {
          print('⚠️ Missing timestamp or quote data');
          return _generateSimulatedHistoricalData(symbol, days);
        }
        
        final opens = quote['open'] as List?;
        final highs = quote['high'] as List?;
        final lows = quote['low'] as List?;
        final closes = quote['close'] as List?;
        final volumes = quote['volume'] as List?;
        
        final historicalData = <Map<String, dynamic>>[];
        
        for (var i = 0; i < timestamps.length; i++) {
          if (opens?[i] != null && highs?[i] != null && lows?[i] != null && closes?[i] != null) {
            historicalData.add({
              'timestamp': timestamps[i] * 1000, // Convert to milliseconds
              'open': (opens![i] as num).toDouble(),
              'high': (highs![i] as num).toDouble(),
              'low': (lows![i] as num).toDouble(),
              'close': (closes![i] as num).toDouble(),
              'volume': volumes?[i] != null ? (volumes![i] as num).toInt() : 0,
            });
          }
        }
        
        print('✅ Retrieved ${historicalData.length} candles for $symbol');
        return historicalData;
      }
    } catch (e) {
      print('❌ Error fetching historical data: $e');
    }
    
    // Fallback to simulated data
    print('⚠️ Using simulated historical data for $symbol');
    return _generateSimulatedHistoricalData(symbol, days);
  }
  
  // Generate realistic simulated historical data
  List<Map<String, dynamic>> _generateSimulatedHistoricalData(String symbol, int days) {
    final basePrice = _getBasePrice(symbol);
    final random = Random();
    final data = <Map<String, dynamic>>[];
    
    var currentPrice = basePrice;
    final now = DateTime.now();
    
    for (var i = days; i >= 0; i--) {
      final timestamp = now.subtract(Duration(days: i));
      
      // Add daily variation (±3%)
      final dailyChange = (random.nextDouble() - 0.5) * 0.06;
      currentPrice = currentPrice * (1 + dailyChange);
      
      // Generate OHLC
      final open = currentPrice * (1 + (random.nextDouble() - 0.5) * 0.01);
      final close = currentPrice * (1 + (random.nextDouble() - 0.5) * 0.01);
      final high = [open, close].reduce((a, b) => a > b ? a : b) * (1 + random.nextDouble() * 0.02);
      final low = [open, close].reduce((a, b) => a < b ? a : b) * (1 - random.nextDouble() * 0.02);
      
      data.add({
        'timestamp': timestamp.millisecondsSinceEpoch,
        'open': open,
        'high': high,
        'low': low,
        'close': close,
        'volume': (random.nextInt(1000000) + 100000),
      });
    }
    
    print('💡 Generated ${data.length} simulated candles for $symbol');
    return data;
  }
}

class PriceData {
  final String symbol;
  final double price;
  final DateTime timestamp;
  final bool isLiveData;

  PriceData({
    required this.symbol,
    required this.price,
    required this.timestamp,
    this.isLiveData = false,
  });
}

class _CachedPrice {
  final PriceData data;
  final DateTime cachedAt;

  _CachedPrice({
    required this.data,
    required this.cachedAt,
  });

  bool get isExpired {
    return DateTime.now().difference(cachedAt) > MarketDataService._cacheDuration;
  }
}


