import 'dart:async';
import 'dart:math';
import '../models/instrument.dart';

/// Signal types
enum SignalType { buy, sell, none }

/// Trading signal
class TradingSignal {
  final String instrument;
  final SignalType type;
  final DateTime timestamp;
  final double price;
  final String reason;
  final double ema9;
  final double ema21;

  TradingSignal({
    required this.instrument,
    required this.type,
    required this.timestamp,
    required this.price,
    required this.reason,
    required this.ema9,
    required this.ema21,
  });

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }
}

/// Signal generator using EMA crossover strategy
class SignalGeneratorService {
  final _signalController = StreamController<TradingSignal>.broadcast();
  Stream<TradingSignal> get signalStream => _signalController.stream;

  Timer? _monitoringTimer;
  bool _isMonitoring = false;

  // Active instruments
  List<String> _activeInstruments = [];

  // Price data for each instrument (simulated 1-min bars)
  final Map<String, List<double>> _priceHistory = {};

  // EMA values
  final Map<String, double> _ema9 = {};
  final Map<String, double> _ema21 = {};

  // Previous signal to detect crossovers
  final Map<String, bool> _previousEma9AboveEma21 = {};

  // Trade counters (reset daily)
  final Map<String, int> _dailyTradeCount = {};
  DateTime? _lastResetDate;

  static const int maxTradesPerDay = 3;
  static const int checkIntervalSeconds = 60; // Check every 60 seconds (1-min bars)

  /// Start monitoring for signals
  void startMonitoring(List<Instrument> instruments) {
    if (_isMonitoring) return;

    _activeInstruments = instruments.map((i) => i.symbol).toList();

    if (_activeInstruments.isEmpty) {
      print('⚠️ No instruments enabled for monitoring');
      return;
    }

    print('\n🚀 Starting signal generator...');
    print('Strategy: EMA9/EMA21 Crossover');
    print('Instruments: ${_activeInstruments.join(", ")}');
    print('Max trades per day: $maxTradesPerDay per instrument');
    print('Check interval: ${checkIntervalSeconds}s (1-min bars)');

    _isMonitoring = true;
    _resetDailyCountsIfNeeded();

    // Initialize price history with some data
    _initializePriceHistory(instruments);

    // Start monitoring timer
    _monitoringTimer = Timer.periodic(
      Duration(seconds: checkIntervalSeconds),
      (_) => _checkForSignals(),
    );

    print('✅ Signal generator started!\n');
  }

  /// Stop monitoring
  void stopMonitoring() {
    if (!_isMonitoring) return;

    print('\n🛑 Stopping signal generator...');
    _isMonitoring = false;
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    print('✅ Signal generator stopped!\n');
  }

  /// Initialize price history with simulated data
  void _initializePriceHistory(List<Instrument> instruments) {
    final random = Random();

    // Base prices for each instrument
    final basePrices = {
      'MNQ': 21000.0,
      'MES': 6000.0,
      'MYM': 43000.0,
      'M2K': 2200.0,
    };

    for (final instrument in instruments) {
      final symbol = instrument.symbol;
      final basePrice = basePrices[symbol] ?? 10000.0;
      final volatility = basePrice * 0.005; // 0.5% volatility

      _priceHistory[symbol] = List.generate(
        50,
        (i) => basePrice + random.nextDouble() * volatility * 2 - volatility,
      );

      _dailyTradeCount[symbol] = 0;
      _calculateEMAs(symbol);
    }
  }

  /// Reset daily trade counts if new day
  void _resetDailyCountsIfNeeded() {
    final now = DateTime.now();
    if (_lastResetDate == null || _lastResetDate!.day != now.day) {
      print('📅 New trading day - resetting trade counts');
      for (final instrument in _activeInstruments) {
        _dailyTradeCount[instrument] = 0;
      }
      _lastResetDate = now;
    }
  }

  /// Check for trading signals
  void _checkForSignals() {
    _resetDailyCountsIfNeeded();

    for (final instrument in _activeInstruments) {
      // Check if we can still trade this instrument today
      final tradeCount = _dailyTradeCount[instrument] ?? 0;
      if (tradeCount >= maxTradesPerDay) {
        continue;
      }

      // Generate new price (simulated market data)
      _generateNewPrice(instrument);

      // Calculate EMAs
      _calculateEMAs(instrument);

      // Check for crossover signal
      final signal = _detectCrossover(instrument);

      if (signal != null && signal.type != SignalType.none) {
        print('\n🎯 SIGNAL DETECTED!');
        print('   Instrument: ${signal.instrument}');
        print('   Type: ${signal.type.name.toUpperCase()}');
        print('   Price: ${signal.price.toStringAsFixed(2)}');
        print('   Reason: ${signal.reason}');
        print('   EMA9: ${signal.ema9.toStringAsFixed(2)}');
        print('   EMA21: ${signal.ema21.toStringAsFixed(2)}');
        print('   Daily trades: $tradeCount/$maxTradesPerDay\n');

        // Increment trade count
        _dailyTradeCount[instrument] = tradeCount + 1;

        // Emit signal
        _signalController.add(signal);
      }
    }
  }

  /// Generate new price (simulated market data)
  void _generateNewPrice(String instrument) {
    final random = Random();
    final history = _priceHistory[instrument]!;
    final lastPrice = history.last;

    // Random walk with slight trend
    final change = random.nextDouble() * 4 - 2; // -2 to +2
    final newPrice = lastPrice + change;

    // Add to history and keep last 50 bars
    history.add(newPrice);
    if (history.length > 50) {
      history.removeAt(0);
    }
  }

  /// Calculate EMAs for instrument
  void _calculateEMAs(String instrument) {
    final prices = _priceHistory[instrument]!;
    if (prices.length < 21) return;

    // Calculate EMA9
    _ema9[instrument] = _calculateEMA(prices, 9);

    // Calculate EMA21
    _ema21[instrument] = _calculateEMA(prices, 21);
  }

  /// Calculate EMA
  double _calculateEMA(List<double> prices, int period) {
    if (prices.length < period) return prices.last;

    final multiplier = 2.0 / (period + 1);
    double ema = prices.sublist(0, period).reduce((a, b) => a + b) / period;

    for (int i = period; i < prices.length; i++) {
      ema = (prices[i] - ema) * multiplier + ema;
    }

    return ema;
  }

  /// Detect EMA crossover signal
  TradingSignal? _detectCrossover(String instrument) {
    final ema9 = _ema9[instrument];
    final ema21 = _ema21[instrument];

    if (ema9 == null || ema21 == null) return null;

    final currentPrice = _priceHistory[instrument]!.last;
    final ema9AboveEma21 = ema9 > ema21;

    // Check if we have previous state
    if (!_previousEma9AboveEma21.containsKey(instrument)) {
      _previousEma9AboveEma21[instrument] = ema9AboveEma21;
      return null;
    }

    final previousEma9AboveEma21 = _previousEma9AboveEma21[instrument]!;

    // Detect crossover
    SignalType signalType = SignalType.none;
    String reason = '';

    if (!previousEma9AboveEma21 && ema9AboveEma21) {
      // Bullish crossover - EMA9 crossed above EMA21
      signalType = SignalType.buy;
      reason = 'EMA9 crossed above EMA21 (Bullish)';
    } else if (previousEma9AboveEma21 && !ema9AboveEma21) {
      // Bearish crossover - EMA9 crossed below EMA21
      signalType = SignalType.sell;
      reason = 'EMA9 crossed below EMA21 (Bearish)';
    }

    // Update previous state
    _previousEma9AboveEma21[instrument] = ema9AboveEma21;

    if (signalType == SignalType.none) return null;

    return TradingSignal(
      instrument: instrument,
      type: signalType,
      timestamp: DateTime.now(),
      price: currentPrice,
      reason: reason,
      ema9: ema9,
      ema21: ema21,
    );
  }

  /// Get current status
  Map<String, dynamic> getStatus() {
    final currentPrices = <String, double>{};
    for (final instrument in _activeInstruments) {
      final history = _priceHistory[instrument];
      currentPrices[instrument] = (history?.isNotEmpty ?? false) 
          ? history!.last 
          : 0;
    }

    return {
      'isMonitoring': _isMonitoring,
      'activeInstruments': List.from(_activeInstruments),
      'dailyTrades': Map.from(_dailyTradeCount),
      'maxTradesPerDay': maxTradesPerDay,
      'ema9': Map.from(_ema9),
      'ema21': Map.from(_ema21),
      'currentPrices': currentPrices,
    };
  }

  void dispose() {
    _monitoringTimer?.cancel();
    _signalController.close();
  }
}
