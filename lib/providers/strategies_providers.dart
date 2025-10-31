import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Strategy model
class Strategy {
  final String id;
  final String name;
  final String description;
  final String riskLevel;
  final String performance;

  Strategy({
    required this.id,
    required this.name,
    required this.description,
    required this.riskLevel,
    required this.performance,
  });
}

// Demo strategies data
final strategiesListProvider = Provider<List<Strategy>>((ref) {
  return [
    Strategy(
      id: 'strategy_c',
      name: 'Momentum Scalper',
      description: 'Short bursts in high volatility',
      riskLevel: 'High',
      performance: '+6.4% (30d)',
    ),
    Strategy(
      id: 'strategy_d',
      name: 'Swing Mean Reversion',
      description: 'Higher timeframe swing entries',
      riskLevel: 'Medium',
      performance: '+4.9% (30d)',
    ),
  ];
});

// Selected strategy state
final selectedStrategyProvider = StateProvider<String?>((ref) => null);

// Session toggles
final asianSessionProvider = StateProvider<bool>((ref) => false);
final londonSessionProvider = StateProvider<bool>((ref) => false);
final newYorkSessionProvider = StateProvider<bool>((ref) => false);

// Persistence helper
class StrategiesPreferences {
  static const String _selectedStrategyKey = 'selected_strategy';
  static const String _asianSessionKey = 'asian_session';
  static const String _londonSessionKey = 'london_session';
  static const String _newYorkSessionKey = 'new_york_session';

  static Future<void> saveStrategy(String? strategyId) async {
    final prefs = await SharedPreferences.getInstance();
    if (strategyId != null) {
      await prefs.setString(_selectedStrategyKey, strategyId);
    } else {
      await prefs.remove(_selectedStrategyKey);
    }
  }

  static Future<String?> loadStrategy() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedStrategyKey);
  }

  static Future<void> saveSessions({
    required bool asian,
    required bool london,
    required bool newYork,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_asianSessionKey, asian);
    await prefs.setBool(_londonSessionKey, london);
    await prefs.setBool(_newYorkSessionKey, newYork);
  }

  static Future<Map<String, bool>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'asian': prefs.getBool(_asianSessionKey) ?? false,
      'london': prefs.getBool(_londonSessionKey) ?? false,
      'newYork': prefs.getBool(_newYorkSessionKey) ?? false,
    };
  }
}
