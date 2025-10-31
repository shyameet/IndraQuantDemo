import 'dart:async';
import 'dart:math';

/// Simple signal generator for MNQ and MES futures
/// Uses basic price crossover logic to trigger buy/sell signals
class FuturesSignalService {
  final Random _random = Random();
  Timer? _signalTimer;
  
  final _signalController = StreamController<FuturesSignal>.broadcast();
  Stream<FuturesSignal> get signalStream => _signalController.stream;
  
  // Price tracking for simple crossover
  final Map<String, List<double>> _priceHistory = {
    'MNQ': [],
    'MES': [],
  };
  
  // Base prices for simulation
  final Map<String, double> _basePrices = {
    'MNQ': 16500.0, // MicroE-mini Nasdaq-100
    'MES': 4800.0,  // MicroE-mini S&P 500
  };

  /// Start monitoring for signals
  void startMonitoring() {
    print('\n🎯 Starting futures signal monitoring...');
    print('Instruments: MNQ, MES');
    print('Signal check interval: 10 seconds');
    
    // Check for signals every 10 seconds
    _signalTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkForSignals();
    });
    
    // Initial check
    _checkForSignals();
  }

  /// Check for trading signals
  void _checkForSignals() {
    // Check both instruments
    for (final instrument in ['MNQ', 'MES']) {
      _updatePrice(instrument);
      final signal = _generateSignal(instrument);
      
      if (signal != null) {
        print('\n🔔 SIGNAL DETECTED!');
        print('   Instrument: ${signal.instrument}');
        print('   Action: ${signal.action}');
        print('   Reason: ${signal.reason}');
        print('   Price: \$${signal.price.toStringAsFixed(2)}');
        
        _signalController.add(signal);
      }
    }
  }

  /// Update price for instrument
  void _updatePrice(String instrument) {
    final basePrice = _basePrices[instrument]!;
    
    // Add small random variation (±0.1%)
    final variation = ((_random.nextDouble() - 0.5) * 0.002) * basePrice;
    final newPrice = basePrice + variation;
    
    _priceHistory[instrument]!.add(newPrice);
    
    // Keep last 5 prices
    if (_priceHistory[instrument]!.length > 5) {
      _priceHistory[instrument]!.removeAt(0);
    }
    
    // Update base price for next iteration
    _basePrices[instrument] = newPrice;
  }

  /// Generate signal based on simple crossover logic
  FuturesSignal? _generateSignal(String instrument) {
    final history = _priceHistory[instrument]!;
    
    // Need at least 3 prices
    if (history.length < 3) return null;
    
    final currentPrice = history.last;
    final prevPrice = history[history.length - 2];
    final prev2Price = history[history.length - 3];
    
    // Simple momentum: if price rising for 2 bars, BUY signal
    if (currentPrice > prevPrice && prevPrice > prev2Price) {
      // Random chance to trigger (20% probability)
      if (_random.nextDouble() < 0.2) {
        return FuturesSignal(
          instrument: instrument,
          action: 'BUY',
          price: currentPrice,
          reason: 'Upward momentum detected (2-bar rise)',
          timestamp: DateTime.now(),
        );
      }
    }
    
    // Simple momentum: if price falling for 2 bars, SELL signal
    if (currentPrice < prevPrice && prevPrice < prev2Price) {
      // Random chance to trigger (20% probability)
      if (_random.nextDouble() < 0.2) {
        return FuturesSignal(
          instrument: instrument,
          action: 'SELL',
          price: currentPrice,
          reason: 'Downward momentum detected (2-bar fall)',
          timestamp: DateTime.now(),
        );
      }
    }
    
    return null;
  }

  /// Stop monitoring
  void stopMonitoring() {
    print('🛑 Stopping futures signal monitoring');
    _signalTimer?.cancel();
  }

  void dispose() {
    _signalTimer?.cancel();
    _signalController.close();
  }
}

/// Futures trading signal
class FuturesSignal {
  final String instrument; // 'MNQ' or 'MES'
  final String action; // 'BUY' or 'SELL'
  final double price;
  final String reason;
  final DateTime timestamp;

  FuturesSignal({
    required this.instrument,
    required this.action,
    required this.price,
    required this.reason,
    required this.timestamp,
  });
}
