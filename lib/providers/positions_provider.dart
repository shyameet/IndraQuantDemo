import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'strategies_providers.dart';
import 'algo_providers.dart';
import 'settings_providers.dart';
import '../services/market_data_service.dart';
import '../services/trading_signals_service.dart';

export '../services/trading_signals_service.dart' show TradingSignal, SignalType;

// Position model
class Position {
  final String id;
  final String symbol;
  final String side;
  final int quantity;
  final double entryPrice;
  final double currentPrice;
  final String strategy;

  Position({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.entryPrice,
    required this.currentPrice,
    required this.strategy,
  });

  double get pnl {
    final multiplier = side == 'Buy' ? 1 : -1;
    return (currentPrice - entryPrice) * quantity * multiplier;
  }

  double get pnlPercentage {
    return ((currentPrice - entryPrice) / entryPrice) * 100 * (side == 'Buy' ? 1 : -1);
  }

  Position copyWith({
    String? id,
    String? symbol,
    String? side,
    int? quantity,
    double? entryPrice,
    double? currentPrice,
    String? strategy,
  }) {
    return Position(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      side: side ?? this.side,
      quantity: quantity ?? this.quantity,
      entryPrice: entryPrice ?? this.entryPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      strategy: strategy ?? this.strategy,
    );
  }
}

// Market data service provider
final marketDataServiceProvider = Provider<MarketDataService>((ref) {
  final service = MarketDataService();
  ref.onDispose(() => service.dispose());
  return service;
});

// Trading signals service provider
final tradingSignalsServiceProvider = Provider<TradingSignalsService>((ref) {
  final marketDataService = ref.watch(marketDataServiceProvider);
  return TradingSignalsService(marketDataService);
});

// Positions state notifier
class PositionsNotifier extends StateNotifier<List<Position>> {
  final MarketDataService _marketDataService;
  final TradingSignalsService _signalsService;
  
  PositionsNotifier(this._marketDataService, this._signalsService) : super([]);

  Timer? _updateTimer;
  StreamSubscription? _priceSubscription;
  final Random _random = Random();
  final Set<String> _activeSymbols = {};

  Future<void> generateMockPositions(String? strategyName, String market, String strategyId) async {
    strategyName ??= 'Default Strategy';

    // Market-specific instruments
    List<String> instruments;
    switch (market) {
      case 'NASDAQ':
        // Tech stocks (using crypto for demo as markets are 24/7)
        instruments = ['AAPL', 'MSFT', 'GOOGL', 'AMZN', 'NVDA', 'TSLA'];
        break;
      case 'Crypto':
        // Major cryptocurrencies
        instruments = ['BTC-USD', 'ETH-USD', 'SOL-USD', 'AVAX-USD', 'MATIC-USD', 'LINK-USD'];
        break;
      default:
        instruments = ['BTC-USD', 'ETH-USD', 'SOL-USD', 'AVAX-USD', 'MATIC-USD', 'LINK-USD'];
    }

    _activeSymbols.clear();
    _activeSymbols.addAll(instruments);

    // Fetch initial prices
    final positions = <Position>[];
    final sides = ['Buy', 'Sell'];
    final positionCount = 2 + _random.nextInt(2); // 2-3 positions only

    print('📊 Generating $positionCount initial positions');

    for (int i = 0; i < positionCount; i++) {
      final symbol = instruments[_random.nextInt(instruments.length)];
      final priceData = await _marketDataService.fetchPrice(symbol);
      final entryPrice = priceData?.price ?? 100.0;
      final side = sides[_random.nextInt(sides.length)];
      final quantity = (1 + _random.nextInt(10)) * 10;

      positions.add(Position(
        id: 'pos_${DateTime.now().millisecondsSinceEpoch}_$i',
        symbol: symbol,
        side: side,
        quantity: quantity,
        entryPrice: entryPrice,
        currentPrice: entryPrice,
        strategy: strategyName!,
      ));
      
      print('   Position ${i + 1}: $side $quantity $symbol @ \$${entryPrice.toStringAsFixed(2)}');
    }

    state = positions;
    _startRealTimePriceUpdates(strategyId);
  }

  void _startRealTimePriceUpdates(String strategyId) {
    _updateTimer?.cancel();
    _priceSubscription?.cancel();

    print('🎯 Starting real-time price updates for strategy: $strategyId');
    print('📍 Active symbols: ${_activeSymbols.join(', ')}');

    // Start real-time updates from market data service
    _marketDataService.startRealTimeUpdates(_activeSymbols.toList());

    // Listen to price stream
    _priceSubscription = _marketDataService.priceStream.listen((priceUpdates) {
      print('\n📥 Received price updates for ${priceUpdates.length} symbols');
      
      if (state.isEmpty) {
        print('⚠️ No positions to update');
        return;
      }

      // Update positions with new prices
      final updatedPositions = state.map((position) {
        final priceData = priceUpdates[position.symbol];
        if (priceData != null) {
          print('🔄 Position updated: ${position.symbol} current price = \$${priceData.price.toStringAsFixed(2)} (was \$${position.currentPrice.toStringAsFixed(2)})');
          return position.copyWith(currentPrice: priceData.price);
        }
        return position;
      }).toList();

      // Trigger state update
      state = updatedPositions;
      print('✅ State updated with ${updatedPositions.length} positions');

      // Check for trading signals
      _checkTradingSignals(strategyId);
    }, onError: (error) {
      print('❌ Error in price stream: $error');
    });
  }

  void _checkTradingSignals(String strategyId) {
    for (final symbol in _activeSymbols) {
      final signal = _signalsService.checkSignal(symbol, strategyId);
      if (signal != null) {
        // Signal detected - emit event for notification
        _signalController.add(signal);
      }
    }
  }

  final _signalController = StreamController<TradingSignal>.broadcast();
  Stream<TradingSignal> get signalStream => _signalController.stream;

  void clearPositions() {
    _updateTimer?.cancel();
    _priceSubscription?.cancel();
    _marketDataService.stopRealTimeUpdates();
    _activeSymbols.clear();
    state = [];
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _priceSubscription?.cancel();
    _signalController.close();
    super.dispose();
  }
}

// Positions provider
final positionsProvider = StateNotifierProvider<PositionsNotifier, List<Position>>((ref) {
  final marketDataService = ref.watch(marketDataServiceProvider);
  final signalsService = ref.watch(tradingSignalsServiceProvider);
  final notifier = PositionsNotifier(marketDataService, signalsService);

  // Watch algo running state
  ref.listen<bool>(algoRunningProvider, (previous, next) {
    if (next) {
      // Algo started - generate positions
      final selectedStrategy = ref.read(selectedStrategyProvider);
      final strategies = ref.read(strategiesListProvider);
      final strategy = strategies.firstWhere(
        (s) => s.id == selectedStrategy,
        orElse: () => strategies.first,
      );
      final selectedMarket = ref.read(selectedMarketProvider);
      notifier.generateMockPositions(strategy.name, selectedMarket, selectedStrategy!);
    } else {
      // Algo stopped - clear positions
      notifier.clearPositions();
    }
  });

  return notifier;
});
