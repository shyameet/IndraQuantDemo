import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/instrument.dart';

/// Instrument settings service
class InstrumentSettingsService {
  List<Instrument> _instruments = [];

  InstrumentSettingsService() {
    _loadSettings();
  }

  /// Get all instruments
  List<Instrument> get instruments => List.unmodifiable(_instruments);

  /// Get enabled instruments
  List<Instrument> get enabledInstruments {
    return _instruments.where((i) => i.isEnabled).toList();
  }

  /// Toggle instrument enabled state
  Future<void> toggleInstrument(String symbol, bool enabled) async {
    final index = _instruments.indexWhere((i) => i.symbol == symbol);
    if (index != -1) {
      _instruments[index] = _instruments[index].copyWith(isEnabled: enabled);
      await _saveSettings();
      print('${enabled ? "✅" : "❌"} $symbol automation ${enabled ? "enabled" : "disabled"}');
    }
  }

  /// Load settings
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('instrument_settings');
      
      if (jsonStr != null) {
        final List<dynamic> json = jsonDecode(jsonStr);
        _instruments = json.map((j) => Instrument.fromJson(j)).toList();
      } else {
        // Initialize with default instruments (all disabled)
        _instruments = SupportedInstruments.all.toList();
        await _saveSettings();
      }
      
      print('📊 Loaded ${_instruments.length} instruments');
      print('✅ Enabled: ${enabledInstruments.map((i) => i.symbol).join(", ")}');
    } catch (e) {
      print('Error loading instrument settings: $e');
      _instruments = SupportedInstruments.all.toList();
    }
  }

  /// Save settings
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = _instruments.map((i) => i.toJson()).toList();
      await prefs.setString('instrument_settings', jsonEncode(json));
    } catch (e) {
      print('Error saving instrument settings: $e');
    }
  }
}
