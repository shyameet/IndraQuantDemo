import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/position.dart';
import '../models/instrument.dart';

/// Portfolio statistics
class PortfolioStats {
  final int totalPositions;
  final double totalUnrealizedPnL;
  final double totalDailyPnL;
  final int totalDailyTrades;
  final int totalDailyWins;
  final int totalDailyLosses;
  final Map<String, int> positionsByInstrument;
  final Map<String, double> pnlByInstrument;

  PortfolioStats({
    required this.totalPositions,
    required this.totalUnrealizedPnL,
    required this.totalDailyPnL,
    required this.totalDailyTrades,
    required this.totalDailyWins,
    required this.totalDailyLosses,
    required this.positionsByInstrument,
    required this.pnlByInstrument,
  });

  double get winRate {
    if (totalDailyTrades == 0) return 0;
    return (totalDailyWins / totalDailyTrades) * 100;
  }
}

/// Portfolio management service
class PortfolioService {
  final _positionsController = StreamController<List<Position>>.broadcast();
  Stream<List<Position>> get positionsStream => _positionsController.stream;

  final List<Position> _positions = [];
  final Map<String, double> _dailyPnL = {};
  final Map<String, int> _dailyTrades = {};
  final Map<String, int> _dailyWins = {};
  final Map<String, int> _dailyLosses = {};

  DateTime? _lastResetDate;

  PortfolioService() {
    _loadPositions();
    _resetDailyStatsIfNeeded();
  }

  /// Get all positions
  List<Position> get positions => List.unmodifiable(_positions);

  /// Get positions for specific instrument
  List<Position> getPositionsByInstrument(String instrument) {
    return _positions.where((p) => p.instrument == instrument).toList();
  }

  /// Add position
  void addPosition(Position position) {
    _positions.add(position);
    _notifyListeners();
    _savePositions();
  }

  /// Update position
  void updatePosition(String id, Position updatedPosition) {
    final index = _positions.indexWhere((p) => p.id == id);
    if (index != -1) {
      _positions[index] = updatedPosition;
      _notifyListeners();
      _savePositions();
    }
  }

  /// Remove position
  void removePosition(String id) {
    _positions.removeWhere((p) => p.id == id);
    _notifyListeners();
    _savePositions();
  }

  /// Update current prices (simulated)
  void updatePrices(Map<String, double> prices) {
    bool updated = false;
    for (var i = 0; i < _positions.length; i++) {
      final instrument = _positions[i].instrument;
      if (prices.containsKey(instrument)) {
        _positions[i] = _positions[i].copyWith(
          currentPrice: prices[instrument],
        );
        updated = true;
      }
    }
    if (updated) {
      _notifyListeners();
    }
  }

  /// Record trade result
  void recordTrade(String instrument, double pnl) {
    _resetDailyStatsIfNeeded();

    _dailyPnL[instrument] = (_dailyPnL[instrument] ?? 0) + pnl;
    _dailyTrades[instrument] = (_dailyTrades[instrument] ?? 0) + 1;

    if (pnl > 0) {
      _dailyWins[instrument] = (_dailyWins[instrument] ?? 0) + 1;
    } else if (pnl < 0) {
      _dailyLosses[instrument] = (_dailyLosses[instrument] ?? 0) + 1;
    }
  }

  /// Get portfolio statistics
  PortfolioStats getStats() {
    _resetDailyStatsIfNeeded();

    final positionsByInstrument = <String, int>{};
    final pnlByInstrument = <String, double>{};

    for (final position in _positions) {
      positionsByInstrument[position.instrument] = 
          (positionsByInstrument[position.instrument] ?? 0) + 1;
      pnlByInstrument[position.instrument] = 
          (pnlByInstrument[position.instrument] ?? 0) + position.unrealizedPnL;
    }

    final totalUnrealizedPnL = _positions.fold<double>(
      0, 
      (sum, p) => sum + p.unrealizedPnL,
    );

    final totalDailyPnL = _dailyPnL.values.fold<double>(0, (sum, pnl) => sum + pnl);
    final totalDailyTrades = _dailyTrades.values.fold<int>(0, (sum, count) => sum + count);
    final totalDailyWins = _dailyWins.values.fold<int>(0, (sum, count) => sum + count);
    final totalDailyLosses = _dailyLosses.values.fold<int>(0, (sum, count) => sum + count);

    return PortfolioStats(
      totalPositions: _positions.length,
      totalUnrealizedPnL: totalUnrealizedPnL,
      totalDailyPnL: totalDailyPnL,
      totalDailyTrades: totalDailyTrades,
      totalDailyWins: totalDailyWins,
      totalDailyLosses: totalDailyLosses,
      positionsByInstrument: positionsByInstrument,
      pnlByInstrument: pnlByInstrument,
    );
  }

  /// Reset daily stats if new day
  void _resetDailyStatsIfNeeded() {
    final now = DateTime.now();
    if (_lastResetDate == null || _lastResetDate!.day != now.day) {
      print('📅 New trading day - resetting portfolio stats');
      _dailyPnL.clear();
      _dailyTrades.clear();
      _dailyWins.clear();
      _dailyLosses.clear();
      _lastResetDate = now;
    }
  }

  void _notifyListeners() {
    _positionsController.add(List.unmodifiable(_positions));
  }

  Future<void> _savePositions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = _positions.map((p) => p.toJson()).toList();
      await prefs.setString('portfolio_positions', jsonEncode(json));
    } catch (e) {
      print('Error saving positions: $e');
    }
  }

  Future<void> _loadPositions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('portfolio_positions');
      if (jsonStr != null) {
        final List<dynamic> json = jsonDecode(jsonStr);
        _positions.clear();
        _positions.addAll(json.map((j) => Position.fromJson(j)));
        _notifyListeners();
      }
    } catch (e) {
      print('Error loading positions: $e');
    }
  }

  void dispose() {
    _positionsController.close();
  }
}
