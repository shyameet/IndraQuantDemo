import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'logging_service.dart';

/// Demo mode service for read-only/simulation mode
class DemoModeService {
  static final DemoModeService _instance = DemoModeService._internal();
  factory DemoModeService() => _instance;
  DemoModeService._internal();

  final LoggingService _logger = LoggingService();
  final _modeController = StreamController<bool>.broadcast();
  Stream<bool> get modeStream => _modeController.stream;

  bool _isDemoMode = true; // Default to demo mode for safety
  bool get isDemoMode => _isDemoMode;
  bool get isLiveMode => !_isDemoMode;

  static const String storageKey = 'demo_mode_enabled';

  /// Initialize demo mode
  Future<void> initialize() async {
    await _loadDemoMode();
    _logger.info('Demo mode initialized: ${_isDemoMode ? "DEMO" : "LIVE"}');
  }

  /// Enable demo mode
  Future<void> enableDemoMode() async {
    if (!_isDemoMode) {
      _isDemoMode = true;
      await _saveDemoMode();
      _modeController.add(true);
      _logger.info('🎮 Demo mode ENABLED - All trades are simulated');
    }
  }

  /// Enable live mode (requires confirmation)
  Future<bool> enableLiveMode({required String confirmationCode}) async {
    // Require explicit confirmation to enable live trading
    const expectedCode = 'ENABLE_LIVE_TRADING';

    if (confirmationCode != expectedCode) {
      _logger.warning('Invalid confirmation code for live mode');
      return false;
    }

    if (_isDemoMode) {
      _isDemoMode = false;
      await _saveDemoMode();
      _modeController.add(false);
      _logger.critical('⚠️ LIVE MODE ENABLED - Real money at risk!');
    }

    return true;
  }

  /// Check if action is allowed in current mode
  bool isActionAllowed(String action) {
    if (_isDemoMode) {
      // In demo mode, all actions are simulated
      _logger.debug('Demo mode: Simulating $action');
      return true;
    }

    // In live mode, log critical actions
    _logger.info('Live mode: Executing $action');
    return true;
  }

  /// Validate order before execution
  bool validateOrder({
    required String instrument,
    required String action,
    required int quantity,
  }) {
    if (_isDemoMode) {
      _logger.debug(
        'Demo mode: Validating order',
        context: {
          'instrument': instrument,
          'action': action,
          'quantity': quantity,
        },
      );
      return true;
    }

    // In live mode, perform additional validation
    _logger.warning(
      'Live mode: Order validation',
      context: {
        'instrument': instrument,
        'action': action,
        'quantity': quantity,
      },
    );

    // Add your live mode validation logic here
    return true;
  }

  /// Get mode display string
  String getModeDisplay() {
    return _isDemoMode ? '🎮 DEMO MODE' : '⚠️ LIVE MODE';
  }

  /// Get mode color
  String getModeColor() {
    return _isDemoMode ? 'green' : 'red';
  }

  /// Load demo mode from storage
  Future<void> _loadDemoMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDemoMode = prefs.getBool(storageKey) ?? true; // Default to demo
    } catch (e) {
      _logger.error('Error loading demo mode: $e');
      _isDemoMode = true; // Fail safe to demo mode
    }
  }

  /// Save demo mode to storage
  Future<void> _saveDemoMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(storageKey, _isDemoMode);
    } catch (e) {
      _logger.error('Error saving demo mode: $e');
    }
  }

  void dispose() {
    _modeController.close();
  }
}
