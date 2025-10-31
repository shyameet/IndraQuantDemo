import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

/// Risk management settings
class RiskSettings {
  int maxTradesPerDay;
  int stopLossTicks;
  int takeProfitTicks;
  double maxRiskPerTradeUsd;
  double dailyMaxLossUsd;

  RiskSettings({
    this.maxTradesPerDay = 3,
    this.stopLossTicks = 10,
    this.takeProfitTicks = 20,
    this.maxRiskPerTradeUsd = 50.0,
    this.dailyMaxLossUsd = 150.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'maxTradesPerDay': maxTradesPerDay,
      'stopLossTicks': stopLossTicks,
      'takeProfitTicks': takeProfitTicks,
      'maxRiskPerTradeUsd': maxRiskPerTradeUsd,
      'dailyMaxLossUsd': dailyMaxLossUsd,
    };
  }

  factory RiskSettings.fromJson(Map<String, dynamic> json) {
    return RiskSettings(
      maxTradesPerDay: json['maxTradesPerDay'] ?? 3,
      stopLossTicks: json['stopLossTicks'] ?? 10,
      takeProfitTicks: json['takeProfitTicks'] ?? 20,
      maxRiskPerTradeUsd: json['maxRiskPerTradeUsd'] ?? 50.0,
      dailyMaxLossUsd: json['dailyMaxLossUsd'] ?? 150.0,
    );
  }
}

/// Risk check result
class RiskCheckResult {
  final bool allowed;
  final String reason;
  final RiskViolationType? violationType;

  RiskCheckResult({
    required this.allowed,
    required this.reason,
    this.violationType,
  });
}

/// Risk violation types
enum RiskViolationType {
  dailyMaxLoss,
  maxTradesReached,
  tradeRiskTooHigh,
}

/// Risk management service
class RiskManagementService {
  static const String _prefsKey = 'risk_settings';
  
  RiskSettings _settings = RiskSettings();
  RiskSettings get settings => _settings;

  final _settingsController = StreamController<RiskSettings>.broadcast();
  Stream<RiskSettings> get settingsStream => _settingsController.stream;

  // Daily tracking
  double _dailyPnL = 0.0;
  int _dailyTradeCount = 0;
  DateTime? _lastResetDate;

  /// Initialize and load settings
  Future<void> initialize() async {
    await _loadSettings();
    _resetDailyCountsIfNeeded();
    print('✅ Risk Management initialized');
    print('   Max trades/day: ${_settings.maxTradesPerDay}');
    print('   SL: ${_settings.stopLossTicks} ticks | TP: ${_settings.takeProfitTicks} ticks');
    print('   Max risk/trade: \$${_settings.maxRiskPerTradeUsd}');
    print('   Daily max loss: \$${_settings.dailyMaxLossUsd}\n');
  }

  /// Load settings from storage
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_prefsKey);
      
      if (jsonString != null) {
        final json = Map<String, dynamic>.from(
          Uri.splitQueryString(jsonString).map(
            (key, value) => MapEntry(key, _parseValue(value)),
          ),
        );
        _settings = RiskSettings.fromJson(json);
        print('📥 Risk settings loaded from storage');
      } else {
        print('📝 Using default risk settings');
      }
    } catch (e) {
      print('⚠️ Error loading risk settings: $e');
    }
  }

  /// Parse value from string
  dynamic _parseValue(String value) {
    if (value == 'true') return true;
    if (value == 'false') return false;
    if (int.tryParse(value) != null) return int.parse(value);
    if (double.tryParse(value) != null) return double.parse(value);
    return value;
  }

  /// Save settings to storage
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = _settings.toJson();
      final jsonString = json.entries
          .map((e) => '${e.key}=${e.value}')
          .join('&');
      await prefs.setString(_prefsKey, jsonString);
      print('💾 Risk settings saved');
    } catch (e) {
      print('⚠️ Error saving risk settings: $e');
    }
  }

  /// Update settings
  Future<void> updateSettings(RiskSettings newSettings) async {
    _settings = newSettings;
    await _saveSettings();
    _settingsController.add(_settings);
    
    print('\n⚙️ Risk settings updated:');
    print('   Max trades/day: ${_settings.maxTradesPerDay}');
    print('   SL: ${_settings.stopLossTicks} ticks | TP: ${_settings.takeProfitTicks} ticks');
    print('   Max risk/trade: \$${_settings.maxRiskPerTradeUsd}');
    print('   Daily max loss: \$${_settings.dailyMaxLossUsd}\n');
  }

  /// Reset daily counts if new day
  void _resetDailyCountsIfNeeded() {
    final now = DateTime.now();
    if (_lastResetDate == null || _lastResetDate!.day != now.day) {
      print('📅 New trading day - resetting daily counters');
      _dailyPnL = 0.0;
      _dailyTradeCount = 0;
      _lastResetDate = now;
    }
  }

  /// Check if trade is allowed
  RiskCheckResult checkTradeAllowed({
    required String instrument,
    required int quantity,
  }) {
    _resetDailyCountsIfNeeded();

    // Check daily max loss
    if (_dailyPnL <= -_settings.dailyMaxLossUsd) {
      return RiskCheckResult(
        allowed: false,
        reason: 'Daily max loss reached (\$${_settings.dailyMaxLossUsd}). Trading paused until tomorrow.',
        violationType: RiskViolationType.dailyMaxLoss,
      );
    }

    // Check max trades per day
    if (_dailyTradeCount >= _settings.maxTradesPerDay) {
      return RiskCheckResult(
        allowed: false,
        reason: 'Max trades per day reached (${_settings.maxTradesPerDay}). No more trades today.',
        violationType: RiskViolationType.maxTradesReached,
      );
    }

    // Check trade risk
    final tradeRisk = _calculateTradeRisk(instrument, quantity);
    if (tradeRisk > _settings.maxRiskPerTradeUsd) {
      return RiskCheckResult(
        allowed: false,
        reason: 'Trade risk (\$${tradeRisk.toStringAsFixed(2)}) exceeds max risk per trade (\$${_settings.maxRiskPerTradeUsd}).',
        violationType: RiskViolationType.tradeRiskTooHigh,
      );
    }

    // All checks passed
    return RiskCheckResult(
      allowed: true,
      reason: 'Trade allowed',
    );
  }

  /// Calculate trade risk
  double _calculateTradeRisk(String instrument, int quantity) {
    final tickValueUsd = instrument == 'MNQ' ? 0.50 : 1.25;
    return _settings.stopLossTicks * tickValueUsd * quantity;
  }

  /// Record trade
  void recordTrade() {
    _dailyTradeCount++;
    print('📊 Daily trade count: $_dailyTradeCount/${_settings.maxTradesPerDay}');
  }

  /// Update daily P&L
  void updateDailyPnL(double pnl) {
    _dailyPnL += pnl;
    print('💰 Daily P&L: \$${_dailyPnL.toStringAsFixed(2)} / -\$${_settings.dailyMaxLossUsd}');
    
    if (_dailyPnL <= -_settings.dailyMaxLossUsd) {
      print('🚨 DAILY MAX LOSS REACHED! Trading paused.');
    }
  }

  /// Get risk status
  Map<String, dynamic> getRiskStatus() {
    _resetDailyCountsIfNeeded();
    
    final remainingTrades = _settings.maxTradesPerDay - _dailyTradeCount;
    final remainingLoss = _settings.dailyMaxLossUsd + _dailyPnL;
    final isBlocked = _dailyPnL <= -_settings.dailyMaxLossUsd || 
                      _dailyTradeCount >= _settings.maxTradesPerDay;

    return {
      'dailyPnL': _dailyPnL,
      'dailyTradeCount': _dailyTradeCount,
      'maxTradesPerDay': _settings.maxTradesPerDay,
      'remainingTrades': remainingTrades,
      'dailyMaxLoss': _settings.dailyMaxLossUsd,
      'remainingLoss': remainingLoss,
      'isBlocked': isBlocked,
      'utilizationPercent': (_dailyTradeCount / _settings.maxTradesPerDay) * 100,
      'lossUtilizationPercent': ((_dailyPnL.abs()) / _settings.dailyMaxLossUsd) * 100,
    };
  }

  /// Check if approaching limits
  bool isApproachingLimits() {
    _resetDailyCountsIfNeeded();
    
    final tradesUsed = _dailyTradeCount / _settings.maxTradesPerDay;
    final lossUsed = _dailyPnL.abs() / _settings.dailyMaxLossUsd;
    
    return tradesUsed >= 0.8 || lossUsed >= 0.8; // 80% threshold
  }

  void dispose() {
    _settingsController.close();
  }
}
