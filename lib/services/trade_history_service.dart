import 'dart:async';
import 'dart:convert';

/// Trade result
enum TradeResult { win, loss, breakeven, open }

/// Trade record
class TradeRecord {
  final String id;
  final String instrument;
  final String side; // BUY or SELL
  final DateTime entryTime;
  final double entryPrice;
  final int quantity;
  final double stopLoss;
  final double takeProfit;
  
  DateTime? exitTime;
  double? exitPrice;
  TradeResult result;
  double profitLossTicks;
  double profitLossUsd;

  TradeRecord({
    required this.id,
    required this.instrument,
    required this.side,
    required this.entryTime,
    required this.entryPrice,
    required this.quantity,
    required this.stopLoss,
    required this.takeProfit,
    this.exitTime,
    this.exitPrice,
    this.result = TradeResult.open,
    this.profitLossTicks = 0,
    this.profitLossUsd = 0,
  });

  String get formattedEntryTime {
    return '${entryTime.month}/${entryTime.day} ${entryTime.hour.toString().padLeft(2, '0')}:${entryTime.minute.toString().padLeft(2, '0')}';
  }

  String get formattedExitTime {
    if (exitTime == null) return 'Open';
    return '${exitTime!.month}/${exitTime!.day} ${exitTime!.hour.toString().padLeft(2, '0')}:${exitTime!.minute.toString().padLeft(2, '0')}';
  }

  String get resultString {
    switch (result) {
      case TradeResult.win:
        return 'WIN';
      case TradeResult.loss:
        return 'LOSS';
      case TradeResult.breakeven:
        return 'BE';
      case TradeResult.open:
        return 'OPEN';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'instrument': instrument,
      'side': side,
      'entryTime': entryTime.toIso8601String(),
      'entryPrice': entryPrice,
      'quantity': quantity,
      'stopLoss': stopLoss,
      'takeProfit': takeProfit,
      'exitTime': exitTime?.toIso8601String(),
      'exitPrice': exitPrice,
      'result': result.name,
      'profitLossTicks': profitLossTicks,
      'profitLossUsd': profitLossUsd,
    };
  }
}

/// Trading statistics
class TradingStatistics {
  final int totalTrades;
  final int winningTrades;
  final int losingTrades;
  final int breakevenTrades;
  final int openTrades;
  final double winRate;
  final double totalProfitLossTicks;
  final double totalProfitLossUsd;
  final double averageWinTicks;
  final double averageLossTicks;
  final double profitFactor;
  final int todayTrades;

  TradingStatistics({
    required this.totalTrades,
    required this.winningTrades,
    required this.losingTrades,
    required this.breakevenTrades,
    required this.openTrades,
    required this.winRate,
    required this.totalProfitLossTicks,
    required this.totalProfitLossUsd,
    required this.averageWinTicks,
    required this.averageLossTicks,
    required this.profitFactor,
    required this.todayTrades,
  });
}

/// Trade history service
class TradeHistoryService {
  final List<TradeRecord> _trades = [];
  final _tradeUpdateController = StreamController<TradeRecord>.broadcast();
  
  Stream<TradeRecord> get tradeUpdateStream => _tradeUpdateController.stream;
  List<TradeRecord> get allTrades => List.unmodifiable(_trades);
  
  // Tick values for P&L calculation
  static const double mnqTickValue = 0.25; // MNQ tick = $0.25
  static const double mesTickValue = 0.25; // MES tick = $0.25
  static const double mnqTickValueUsd = 0.50; // MNQ: $0.50 per tick
  static const double mesTickValueUsd = 1.25; // MES: $1.25 per tick

  /// Add new trade
  TradeRecord addTrade({
    required String instrument,
    required String side,
    required double entryPrice,
    int quantity = 1,
    int stopLossTicks = 10,
    int takeProfitTicks = 20,
  }) {
    final trade = TradeRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      instrument: instrument,
      side: side,
      entryTime: DateTime.now(),
      entryPrice: entryPrice,
      quantity: quantity,
      stopLoss: entryPrice - (stopLossTicks * _getTickValue(instrument)),
      takeProfit: entryPrice + (takeProfitTicks * _getTickValue(instrument)),
    );

    _trades.add(trade);
    _tradeUpdateController.add(trade);

    print('\n📝 Trade recorded:');
    print('   ID: ${trade.id}');
    print('   ${trade.side} ${trade.instrument} @ ${trade.entryPrice.toStringAsFixed(2)}');
    print('   SL: ${trade.stopLoss.toStringAsFixed(2)} | TP: ${trade.takeProfit.toStringAsFixed(2)}\n');

    // Simulate trade closure after 2-5 minutes (for demo)
    _simulateTradeClose(trade);

    return trade;
  }

  /// Simulate trade closure (for demo purposes)
  void _simulateTradeClose(TradeRecord trade) {
    // Random delay between 2-5 minutes
    final delaySeconds = 120 + (DateTime.now().millisecond % 180);
    
    Future.delayed(Duration(seconds: delaySeconds), () {
      // Randomly hit TP or SL (60% win rate for demo)
      final hitTakeProfit = DateTime.now().millisecond % 100 < 60;
      
      closeTrade(
        tradeId: trade.id,
        exitPrice: hitTakeProfit ? trade.takeProfit : trade.stopLoss,
        result: hitTakeProfit ? TradeResult.win : TradeResult.loss,
      );
    });
  }

  /// Close trade
  void closeTrade({
    required String tradeId,
    required double exitPrice,
    required TradeResult result,
  }) {
    final trade = _trades.firstWhere(
      (t) => t.id == tradeId,
      orElse: () => throw Exception('Trade not found'),
    );

    if (trade.result != TradeResult.open) {
      print('⚠️ Trade already closed: $tradeId');
      return;
    }

    trade.exitTime = DateTime.now();
    trade.exitPrice = exitPrice;
    trade.result = result;

    // Calculate P&L
    final priceDiff = trade.side == 'BUY'
        ? exitPrice - trade.entryPrice
        : trade.entryPrice - exitPrice;

    final tickValue = _getTickValue(trade.instrument);
    trade.profitLossTicks = priceDiff / tickValue;
    trade.profitLossUsd = trade.profitLossTicks * _getTickValueUsd(trade.instrument);

    _tradeUpdateController.add(trade);

    print('\n✅ Trade closed:');
    print('   ID: ${trade.id}');
    print('   ${trade.side} ${trade.instrument}');
    print('   Entry: ${trade.entryPrice.toStringAsFixed(2)} → Exit: ${exitPrice.toStringAsFixed(2)}');
    print('   Result: ${trade.resultString}');
    print('   P&L: ${trade.profitLossTicks.toStringAsFixed(1)} ticks (\$${trade.profitLossUsd.toStringAsFixed(2)})\n');
  }

  /// Get tick value for instrument
  double _getTickValue(String instrument) {
    switch (instrument) {
      case 'MNQ':
        return mnqTickValue;
      case 'MES':
        return mesTickValue;
      default:
        return 0.25;
    }
  }

  /// Get tick value in USD for instrument
  double _getTickValueUsd(String instrument) {
    switch (instrument) {
      case 'MNQ':
        return mnqTickValueUsd;
      case 'MES':
        return mesTickValueUsd;
      default:
        return 1.0;
    }
  }

  /// Get trading statistics
  TradingStatistics getStatistics() {
    final closedTrades = _trades.where((t) => t.result != TradeResult.open).toList();
    final winningTrades = closedTrades.where((t) => t.result == TradeResult.win).toList();
    final losingTrades = closedTrades.where((t) => t.result == TradeResult.loss).toList();
    final breakevenTrades = closedTrades.where((t) => t.result == TradeResult.breakeven).toList();
    final openTrades = _trades.where((t) => t.result == TradeResult.open).toList();

    final totalTrades = closedTrades.length;
    final winRate = totalTrades > 0 ? (winningTrades.length / totalTrades) * 100 : 0.0;

    final totalProfitLossTicks = closedTrades.fold<double>(
      0,
      (sum, trade) => sum + trade.profitLossTicks,
    );

    final totalProfitLossUsd = closedTrades.fold<double>(
      0,
      (sum, trade) => sum + trade.profitLossUsd,
    );

    final averageWinTicks = winningTrades.isNotEmpty
        ? winningTrades.fold<double>(0, (sum, t) => sum + t.profitLossTicks) / winningTrades.length
        : 0.0;

    final averageLossTicks = losingTrades.isNotEmpty
        ? losingTrades.fold<double>(0, (sum, t) => sum + t.profitLossTicks.abs()) / losingTrades.length
        : 0.0;

    final totalWinUsd = winningTrades.fold<double>(0, (sum, t) => sum + t.profitLossUsd);
    final totalLossUsd = losingTrades.fold<double>(0, (sum, t) => sum + t.profitLossUsd.abs());
    final profitFactor = totalLossUsd > 0 ? totalWinUsd / totalLossUsd : 0.0;

    // Today's trades
    final today = DateTime.now();
    final todayTrades = _trades.where((t) {
      return t.entryTime.year == today.year &&
          t.entryTime.month == today.month &&
          t.entryTime.day == today.day;
    }).length;

    return TradingStatistics(
      totalTrades: totalTrades,
      winningTrades: winningTrades.length,
      losingTrades: losingTrades.length,
      breakevenTrades: breakevenTrades.length,
      openTrades: openTrades.length,
      winRate: winRate,
      totalProfitLossTicks: totalProfitLossTicks,
      totalProfitLossUsd: totalProfitLossUsd,
      averageWinTicks: averageWinTicks,
      averageLossTicks: averageLossTicks,
      profitFactor: profitFactor,
      todayTrades: todayTrades,
    );
  }

  /// Get recent trades
  List<TradeRecord> getRecentTrades({int count = 10}) {
    final sorted = List<TradeRecord>.from(_trades)
      ..sort((a, b) => b.entryTime.compareTo(a.entryTime));
    return sorted.take(count).toList();
  }

  /// Export trade history as JSON
  String exportToJson() {
    final data = {
      'exportDate': DateTime.now().toIso8601String(),
      'totalTrades': _trades.length,
      'trades': _trades.map((t) => t.toJson()).toList(),
      'statistics': {
        'totalTrades': getStatistics().totalTrades,
        'winRate': getStatistics().winRate,
        'totalProfitLossUsd': getStatistics().totalProfitLossUsd,
      },
    };
    return jsonEncode(data);
  }

  /// Get trades filtered by instrument
  List<TradeRecord> getTradesByInstrument(String instrument) {
    return _trades.where((t) => t.instrument == instrument).toList();
  }

  /// Get statistics for specific instrument
  TradingStatistics getStatisticsByInstrument(String instrument) {
    final instrumentTrades = getTradesByInstrument(instrument);
    final closedTrades = instrumentTrades.where((t) => t.result != TradeResult.open).toList();
    final winningTrades = closedTrades.where((t) => t.result == TradeResult.win).toList();
    final losingTrades = closedTrades.where((t) => t.result == TradeResult.loss).toList();
    final breakevenTrades = closedTrades.where((t) => t.result == TradeResult.breakeven).toList();
    final openTrades = instrumentTrades.where((t) => t.result == TradeResult.open).toList();

    final totalTrades = closedTrades.length;
    final winRate = totalTrades > 0 ? (winningTrades.length / totalTrades) * 100 : 0.0;

    final totalProfitLossTicks = closedTrades.fold<double>(
      0,
      (sum, trade) => sum + trade.profitLossTicks,
    );

    final totalProfitLossUsd = closedTrades.fold<double>(
      0,
      (sum, trade) => sum + trade.profitLossUsd,
    );

    final averageWinTicks = winningTrades.isNotEmpty
        ? winningTrades.fold<double>(0, (sum, t) => sum + t.profitLossTicks) / winningTrades.length
        : 0.0;

    final averageLossTicks = losingTrades.isNotEmpty
        ? losingTrades.fold<double>(0, (sum, t) => sum + t.profitLossTicks.abs()) / losingTrades.length
        : 0.0;

    final totalWinUsd = winningTrades.fold<double>(0, (sum, t) => sum + t.profitLossUsd);
    final totalLossUsd = losingTrades.fold<double>(0, (sum, t) => sum + t.profitLossUsd.abs());
    final profitFactor = totalLossUsd > 0 ? totalWinUsd / totalLossUsd : 0.0;

    final today = DateTime.now();
    final todayTrades = instrumentTrades.where((t) {
      return t.entryTime.year == today.year &&
          t.entryTime.month == today.month &&
          t.entryTime.day == today.day;
    }).length;

    return TradingStatistics(
      totalTrades: totalTrades,
      winningTrades: winningTrades.length,
      losingTrades: losingTrades.length,
      breakevenTrades: breakevenTrades.length,
      openTrades: openTrades.length,
      winRate: winRate,
      totalProfitLossTicks: totalProfitLossTicks,
      totalProfitLossUsd: totalProfitLossUsd,
      averageWinTicks: averageWinTicks,
      averageLossTicks: averageLossTicks,
      profitFactor: profitFactor,
      todayTrades: todayTrades,
    );
  }

  /// Clear all trades
  void clearHistory() {
    _trades.clear();
    print('🗑️ Trade history cleared');
  }

  void dispose() {
    _tradeUpdateController.close();
  }
}
