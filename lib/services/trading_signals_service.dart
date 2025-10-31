import 'market_data_service.dart';

enum SignalType { buy, sell, none }

class TradingSignal {
  final String symbol;
  final SignalType type;
  final String strategy;
  final double price;
  final String reason;
  final DateTime timestamp;

  TradingSignal({
    required this.symbol,
    required this.type,
    required this.strategy,
    required this.price,
    required this.reason,
    required this.timestamp,
  });
}

class BacktestTrade {
  final DateTime entryTime;
  final double entryPrice;
  final DateTime? exitTime;
  final double? exitPrice;
  final double pnl;
  final String reason;
  final String type; // 'BUY' or 'SELL'

  BacktestTrade({
    required this.entryTime,
    required this.entryPrice,
    this.exitTime,
    this.exitPrice,
    required this.pnl,
    required this.reason,
    required this.type,
  });
}

class BacktestResult {
  final int totalTrades;
  final int winningTrades;
  final int losingTrades;
  final double totalPnL;
  final double winRate;
  final double bestTrade;
  final double worstTrade;
  final List<BacktestTrade> trades;
  final String symbol;
  final String strategy;

  BacktestResult({
    required this.totalTrades,
    required this.winningTrades,
    required this.losingTrades,
    required this.totalPnL,
    required this.winRate,
    required this.bestTrade,
    required this.worstTrade,
    required this.trades,
    required this.symbol,
    required this.strategy,
  });
}

class TradingSignalsService {
  final MarketDataService _marketDataService;

  TradingSignalsService(this._marketDataService);

  // Moving Average Crossover Strategy
  TradingSignal? checkMovingAverageCrossover(String symbol) {
    final sma10 = _marketDataService.calculateSMA(symbol, 10);
    final sma20 = _marketDataService.calculateSMA(symbol, 20);
    final history = _marketDataService.getPriceHistory(symbol);
    
    if (sma10 == null || sma20 == null || history.length < 21) {
      return null;
    }
    
    final currentPrice = history.last;
    
    // Calculate previous SMAs
    final prevHistory = history.sublist(0, history.length - 1);
    double prevSma10 = 0;
    double prevSma20 = 0;
    
    if (prevHistory.length >= 10) {
      prevSma10 = prevHistory.sublist(prevHistory.length - 10).reduce((a, b) => a + b) / 10;
    }
    if (prevHistory.length >= 20) {
      prevSma20 = prevHistory.sublist(prevHistory.length - 20).reduce((a, b) => a + b) / 20;
    }
    
    // Bullish crossover: SMA10 crosses above SMA20
    if (prevSma10 <= prevSma20 && sma10 > sma20) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.buy,
        strategy: 'Moving Average Crossover',
        price: currentPrice,
        reason: 'SMA(10) crossed above SMA(20)',
        timestamp: DateTime.now(),
      );
    }
    
    // Bearish crossover: SMA10 crosses below SMA20
    if (prevSma10 >= prevSma20 && sma10 < sma20) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.sell,
        strategy: 'Moving Average Crossover',
        price: currentPrice,
        reason: 'SMA(10) crossed below SMA(20)',
        timestamp: DateTime.now(),
      );
    }
    
    return null;
  }

  // RSI Reversal Strategy
  TradingSignal? checkRSIReversal(String symbol) {
    final rsi = _marketDataService.calculateRSI(symbol, 14);
    final history = _marketDataService.getPriceHistory(symbol);
    
    if (rsi == null || history.isEmpty) {
      return null;
    }
    
    final currentPrice = history.last;
    
    // Oversold condition: RSI < 30 (Buy signal)
    if (rsi < 30) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.buy,
        strategy: 'RSI Reversal',
        price: currentPrice,
        reason: 'RSI oversold (${rsi.toStringAsFixed(1)})',
        timestamp: DateTime.now(),
      );
    }
    
    // Overbought condition: RSI > 70 (Sell signal)
    if (rsi > 70) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.sell,
        strategy: 'RSI Reversal',
        price: currentPrice,
        reason: 'RSI overbought (${rsi.toStringAsFixed(1)})',
        timestamp: DateTime.now(),
      );
    }
    
    return null;
  }

  // Momentum Scalper Strategy (for high volatility)
  TradingSignal? checkMomentumScalper(String symbol) {
    final history = _marketDataService.getPriceHistory(symbol);
    
    if (history.length < 5) return null;
    
    final currentPrice = history.last;
    final recentPrices = history.sublist(history.length - 5);
    
    // Calculate short-term momentum
    final priceChange = (currentPrice - recentPrices.first) / recentPrices.first;
    
    // Strong upward momentum (> 0.5% in 5 periods)
    if (priceChange > 0.005) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.buy,
        strategy: 'Momentum Scalper',
        price: currentPrice,
        reason: 'Strong upward momentum (+${(priceChange * 100).toStringAsFixed(2)}%)',
        timestamp: DateTime.now(),
      );
    }
    
    // Strong downward momentum (< -0.5% in 5 periods)
    if (priceChange < -0.005) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.sell,
        strategy: 'Momentum Scalper',
        price: currentPrice,
        reason: 'Strong downward momentum (${(priceChange * 100).toStringAsFixed(2)}%)',
        timestamp: DateTime.now(),
      );
    }
    
    return null;
  }

  // Swing Mean Reversion Strategy
  TradingSignal? checkSwingMeanReversion(String symbol) {
    final sma20 = _marketDataService.calculateSMA(symbol, 20);
    final history = _marketDataService.getPriceHistory(symbol);
    
    if (sma20 == null || history.isEmpty) return null;
    
    final currentPrice = history.last;
    final deviation = (currentPrice - sma20) / sma20;
    
    // Price significantly below mean (> 2% deviation) - Buy signal
    if (deviation < -0.02) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.buy,
        strategy: 'Swing Mean Reversion',
        price: currentPrice,
        reason: 'Price ${(deviation * 100).toStringAsFixed(1)}% below SMA(20)',
        timestamp: DateTime.now(),
      );
    }
    
    // Price significantly above mean (> 2% deviation) - Sell signal
    if (deviation > 0.02) {
      return TradingSignal(
        symbol: symbol,
        type: SignalType.sell,
        strategy: 'Swing Mean Reversion',
        price: currentPrice,
        reason: 'Price ${(deviation * 100).toStringAsFixed(1)}% above SMA(20)',
        timestamp: DateTime.now(),
      );
    }
    
    return null;
  }

  TradingSignal? checkSignal(String symbol, String strategyId) {
    final history = _marketDataService.getPriceHistory(symbol);
    print('🔍 Checking signal for $symbol (strategy: $strategyId)');
    print('   Price history: ${history.length} data points');
    
    if (history.isEmpty) {
      print('   ⚠️ No price history available');
      return null;
    }
    
    print('   Latest price: \$${history.last.toStringAsFixed(2)}');
    
    TradingSignal? signal;
    switch (strategyId) {
      case 'strategy_c': // Momentum Scalper
        print('   Using Momentum Scalper strategy');
        signal = checkMomentumScalper(symbol);
        break;
      case 'strategy_d': // Swing Mean Reversion
        print('   Using Swing Mean Reversion strategy');
        signal = checkSwingMeanReversion(symbol);
        break;
      default:
        print('   Using MA Crossover / RSI strategy');
        // Try both MA Crossover and RSI
        signal = checkMovingAverageCrossover(symbol) ?? checkRSIReversal(symbol);
    }
    
    if (signal != null) {
      if (signal.type == SignalType.buy) {
        print('   🟢 BUY SIGNAL: $symbol @ \$${signal.price.toStringAsFixed(2)} - ${signal.reason}');
      } else if (signal.type == SignalType.sell) {
        print('   🔴 SELL SIGNAL: $symbol @ \$${signal.price.toStringAsFixed(2)} - ${signal.reason}');
      }
    } else {
      print('   ⚪ No signal detected');
    }
    
    return signal;
  }

  // Run backtest on historical data
  Future<BacktestResult> runBacktest(
    String symbol,
    String strategyName,
    List<Map<String, dynamic>> historicalData,
  ) async {
    print('📊 Running backtest for $symbol using $strategyName strategy');
    print('   Historical data points: ${historicalData.length}');

    final trades = <BacktestTrade>[];
    BacktestTrade? openPosition;
    
    // Build price history for indicators
    final priceHistory = <double>[];
    
    for (var i = 0; i < historicalData.length; i++) {
      final candle = historicalData[i];
      final closePrice = candle['close'] as double;
      final timestamp = DateTime.fromMillisecondsSinceEpoch(candle['timestamp'] as int);
      
      priceHistory.add(closePrice);
      
      // Need at least 30 data points for indicators
      if (priceHistory.length < 30) continue;
      
      // Calculate indicators
      final sma10 = _calculateSMA(priceHistory, 10);
      final sma30 = _calculateSMA(priceHistory, 30);
      final rsi = _calculateRSI(priceHistory, 14);
      
      // Check for signals based on strategy
      String? signal;
      String? reason;
      
      if (strategyName.contains('Momentum')) {
        // Momentum Scalper: Check for momentum
        if (priceHistory.length >= 5) {
          final recentPrices = priceHistory.sublist(priceHistory.length - 5);
          final priceChange = (closePrice - recentPrices.first) / recentPrices.first;
          
          if (priceChange > 0.005) {
            signal = 'BUY';
            reason = 'Strong upward momentum (+${(priceChange * 100).toStringAsFixed(2)}%)';
          } else if (priceChange < -0.005) {
            signal = 'SELL';
            reason = 'Strong downward momentum (${(priceChange * 100).toStringAsFixed(2)}%)';
          }
        }
      } else if (strategyName.contains('Mean Reversion')) {
        // Mean Reversion: Check RSI
        if (rsi != null) {
          if (rsi < 30) {
            signal = 'BUY';
            reason = 'RSI oversold (${rsi.toStringAsFixed(1)})';
          } else if (rsi > 70) {
            signal = 'SELL';
            reason = 'RSI overbought (${rsi.toStringAsFixed(1)})';
          }
        }
      } else {
        // Default: MA Crossover
        if (i > 0 && sma10 != null && sma30 != null) {
          final prevSma10 = _calculateSMA(priceHistory.sublist(0, priceHistory.length - 1), 10);
          final prevSma30 = _calculateSMA(priceHistory.sublist(0, priceHistory.length - 1), 30);
          
          if (prevSma10 != null && prevSma30 != null) {
            if (prevSma10 <= prevSma30 && sma10 > sma30) {
              signal = 'BUY';
              reason = 'SMA(10) crossed above SMA(30)';
            } else if (prevSma10 >= prevSma30 && sma10 < sma30) {
              signal = 'SELL';
              reason = 'SMA(10) crossed below SMA(30)';
            }
          }
        }
      }
      
      // Process signal
      if (signal == 'BUY' && openPosition == null) {
        // Open long position
        openPosition = BacktestTrade(
          entryTime: timestamp,
          entryPrice: closePrice,
          pnl: 0,
          reason: reason ?? 'Buy signal',
          type: 'BUY',
        );
        print('   📈 Backtest Trade: BUY $symbol @ \$${closePrice.toStringAsFixed(2)} - $reason');
      } else if (signal == 'SELL' && openPosition != null) {
        // Close position
        final pnl = closePrice - openPosition.entryPrice;
        final closedTrade = BacktestTrade(
          entryTime: openPosition.entryTime,
          entryPrice: openPosition.entryPrice,
          exitTime: timestamp,
          exitPrice: closePrice,
          pnl: pnl,
          reason: reason ?? 'Sell signal',
          type: 'SELL',
        );
        trades.add(closedTrade);
        print('   📉 Backtest Trade: SELL $symbol @ \$${closePrice.toStringAsFixed(2)} - P&L: \$${pnl.toStringAsFixed(2)}');
        openPosition = null;
      }
    }
    
    // Close any open position at the end
    if (openPosition != null && historicalData.isNotEmpty) {
      final lastCandle = historicalData.last;
      final lastPrice = lastCandle['close'] as double;
      final lastTimestamp = DateTime.fromMillisecondsSinceEpoch(lastCandle['timestamp'] as int);
      final pnl = lastPrice - openPosition.entryPrice;
      
      trades.add(BacktestTrade(
        entryTime: openPosition.entryTime,
        entryPrice: openPosition.entryPrice,
        exitTime: lastTimestamp,
        exitPrice: lastPrice,
        pnl: pnl,
        reason: 'Position closed at end of backtest',
        type: 'SELL',
      ));
    }
    
    // Calculate statistics
    final totalTrades = trades.length;
    final winningTrades = trades.where((t) => t.pnl > 0).length;
    final losingTrades = trades.where((t) => t.pnl < 0).length;
    final totalPnL = trades.fold<double>(0, (sum, t) => sum + t.pnl);
    final winRate = totalTrades > 0 ? (winningTrades / totalTrades) * 100 : 0.0;
    final bestTrade = trades.isEmpty ? 0.0 : trades.map((t) => t.pnl).reduce((a, b) => a > b ? a : b);
    final worstTrade = trades.isEmpty ? 0.0 : trades.map((t) => t.pnl).reduce((a, b) => a < b ? a : b);
    
    print('✅ Backtest complete: $totalTrades trades, Win rate: ${winRate.toStringAsFixed(1)}%, Total P&L: \$${totalPnL.toStringAsFixed(2)}');
    
    return BacktestResult(
      totalTrades: totalTrades,
      winningTrades: winningTrades,
      losingTrades: losingTrades,
      totalPnL: totalPnL,
      winRate: winRate,
      bestTrade: bestTrade,
      worstTrade: worstTrade,
      trades: trades,
      symbol: symbol,
      strategy: strategyName,
    );
  }
  
  double? _calculateSMA(List<double> prices, int period) {
    if (prices.length < period) return null;
    final recentPrices = prices.sublist(prices.length - period);
    return recentPrices.reduce((a, b) => a + b) / period;
  }
  
  double? _calculateRSI(List<double> prices, int period) {
    if (prices.length < period + 1) return null;
    
    double gains = 0;
    double losses = 0;
    
    for (int i = prices.length - period; i < prices.length; i++) {
      final change = prices[i] - prices[i - 1];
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
}


