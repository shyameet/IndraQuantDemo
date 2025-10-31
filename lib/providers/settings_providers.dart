import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/instrument_settings_service.dart';
import '../services/portfolio_service.dart';

// Theme mode provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('theme_mode') ?? false;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = newMode;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('theme_mode', newMode == ThemeMode.dark);
  }
}

// Risk management providers
final maxDailyDrawdownProvider = StateNotifierProvider<MaxDailyDrawdownNotifier, double>((ref) {
  return MaxDailyDrawdownNotifier();
});

class MaxDailyDrawdownNotifier extends StateNotifier<double> {
  MaxDailyDrawdownNotifier() : super(5.0) {
    _loadValue();
  }

  Future<void> _loadValue() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getDouble('max_daily_drawdown') ?? 5.0;
  }

  Future<void> setValue(double value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('max_daily_drawdown', value);
  }
}

final maxOpenTradesProvider = StateNotifierProvider<MaxOpenTradesNotifier, int>((ref) {
  return MaxOpenTradesNotifier();
});

class MaxOpenTradesNotifier extends StateNotifier<int> {
  MaxOpenTradesNotifier() : super(3) {
    _loadValue();
  }

  Future<void> _loadValue() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt('max_open_trades') ?? 3;
  }

  Future<void> setValue(int value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('max_open_trades', value);
  }
}

// Market preference provider
final selectedMarketProvider = StateNotifierProvider<SelectedMarketNotifier, String>((ref) {
  return SelectedMarketNotifier();
});

class SelectedMarketNotifier extends StateNotifier<String> {
  SelectedMarketNotifier() : super('NASDAQ') {
    _loadValue();
  }

  Future<void> _loadValue() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString('selected_market') ?? 'NASDAQ';
  }

  Future<void> setValue(String value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_market', value);
  }
}

// Broker model
class Broker {
  final String name;
  final String logo;
  final bool isConnected;

  Broker({
    required this.name,
    required this.logo,
    this.isConnected = false,
  });
}

// Brokers list provider
final brokersListProvider = Provider<List<Broker>>((ref) {
  return [
    Broker(name: 'Zerodha', logo: '🔷'),
    Broker(name: 'Dhan', logo: '💎'),
    Broker(name: 'Groww', logo: '🌱'),
    Broker(name: 'Fyers', logo: '🚀'),
  ];
});


// Service providers
final instrumentSettingsServiceProvider = Provider<InstrumentSettingsService>((ref) {
  return InstrumentSettingsService();
});

final portfolioServiceProvider = Provider<PortfolioService>((ref) {
  return PortfolioService();
});
