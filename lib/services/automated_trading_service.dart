import 'dart:async';
import 'dart:math';
import 'signal_generator_service.dart';
import 'crosstrade_service.dart';
import 'trade_history_service.dart';
import 'risk_management_service.dart';
import 'instrument_settings_service.dart';

/// Trade execution record
class TradeExecution {
  final String instrument;
  final String action;
  final DateTime timestamp;
  final bool success;
  final String message;
  final TradingSignal signal;

  TradeExecution({
    required this.instrument,
    required this.action,
    required this.timestamp,
    required this.success,
    required this.message,
    required this.signal,
  });

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }
}

/// Automated trading service
class AutomatedTradingService {
  final SignalGeneratorService signalGenerator;
  final CrossTradeService crossTradeService;
  final TradeHistoryService tradeHistoryService;
  final RiskManagementService riskManagementService;
  final InstrumentSettingsService instrumentSettingsService;

  final _executionController = StreamController<TradeExecution>.broadcast();
  Stream<TradeExecution> get executionStream => _executionController.stream;

  final List<TradeExecution> _executionHistory = [];
  List<TradeExecution> get executionHistory => List.unmodifiable(_executionHistory);

  StreamSubscription? _signalSubscription;
  bool _isActive = false;

  AutomatedTradingService({
    required this.signalGenerator,
    required this.crossTradeService,
    required this.tradeHistoryService,
    required this.riskManagementService,
    required this.instrumentSettingsService,
  });

  /// Start automated trading
  void start() {
    if (_isActive) return;

    final enabledInstruments = instrumentSettingsService.enabledInstruments;
    
    if (enabledInstruments.isEmpty) {
      print('⚠️ No instruments enabled for trading');
      return;
    }

    print('\n🤖 Starting automated trading...');
    print('Enabled instruments: ${enabledInstruments.map((i) => i.symbol).join(", ")}');
    _isActive = true;

    // Start signal generator with enabled instruments
    signalGenerator.startMonitoring(enabledInstruments);

    // Listen to signals and execute trades
    _signalSubscription = signalGenerator.signalStream.listen(_handleSignal);

    print('✅ Automated trading active!\n');
  }

  /// Stop automated trading
  void stop() {
    if (!_isActive) return;

    print('\n🛑 Stopping automated trading...');
    _isActive = false;

    // Stop signal generator
    signalGenerator.stopMonitoring();

    // Cancel signal subscription
    _signalSubscription?.cancel();
    _signalSubscription = null;

    print('✅ Automated trading stopped!\n');
  }

  /// Handle trading signal
  Future<void> _handleSignal(TradingSignal signal) async {
    print('\n📨 Received signal: ${signal.type.name.toUpperCase()} ${signal.instrument}');
    
    // Check risk management
    final riskCheck = riskManagementService.checkTradeAllowed(
      instrument: signal.instrument,
      quantity: 1,
    );

    if (!riskCheck.allowed) {
      print('🚫 Trade blocked by risk management!');
      print('   Reason: ${riskCheck.reason}');
      
      final execution = TradeExecution(
        instrument: signal.instrument,
        action: signal.type == SignalType.buy ? 'BUY' : 'SELL',
        timestamp: DateTime.now(),
        success: false,
        message: 'Blocked: ${riskCheck.reason}',
        signal: signal,
      );
      
      _executionHistory.add(execution);
      _executionController.add(execution);
      return;
    }

    print('   Executing order...');

    try {
      // Determine action
      final action = signal.type == SignalType.buy ? 'BUY' : 'SELL';

      // Get risk settings
      final settings = riskManagementService.settings;

      // Send order to CrossTrade
      final response = await crossTradeService.sendTestOrder(
        symbol: signal.instrument,
        action: action,
        quantity: 1,
        stopLossTicks: settings.stopLossTicks,
        takeProfitTicks: settings.takeProfitTicks,
      );

      // Create execution record
      final execution = TradeExecution(
        instrument: signal.instrument,
        action: action,
        timestamp: DateTime.now(),
        success: response.success,
        message: response.success
            ? 'Order sent successfully'
            : response.errorMessage ?? 'Order failed',
        signal: signal,
      );

      // Add to history
      _executionHistory.add(execution);

      // Emit execution event
      _executionController.add(execution);

      if (response.success) {
        print('✅ Order executed successfully!');
        print('   ${execution.action} ${execution.instrument}');
        print('   Check NinjaTrader for confirmation\n');

        // Record trade in history
        final random = Random();
        final basePrice = signal.instrument == 'MNQ' ? 21000.0 : 6000.0;
        final entryPrice = basePrice + (random.nextDouble() * 100 - 50);
        
        // Record trade
        tradeHistoryService.addTrade(
          instrument: signal.instrument,
          side: action,
          entryPrice: entryPrice,
          quantity: 1,
          stopLossTicks: settings.stopLossTicks,
          takeProfitTicks: settings.takeProfitTicks,
        );

        // Update risk management
        riskManagementService.recordTrade();
      } else {
        print('❌ Order execution failed!');
        print('   Error: ${execution.message}\n');
      }
    } catch (e) {
      print('❌ Error executing order: $e\n');

      final execution = TradeExecution(
        instrument: signal.instrument,
        action: signal.type == SignalType.buy ? 'BUY' : 'SELL',
        timestamp: DateTime.now(),
        success: false,
        message: 'Exception: $e',
        signal: signal,
      );

      _executionHistory.add(execution);
      _executionController.add(execution);
    }
  }

  /// Get current status
  Map<String, dynamic> getStatus() {
    final signalStatus = signalGenerator.getStatus();
    return {
      'isActive': _isActive,
      'totalExecutions': _executionHistory.length,
      'successfulExecutions': _executionHistory.where((e) => e.success).length,
      'failedExecutions': _executionHistory.where((e) => !e.success).length,
      ...signalStatus,
    };
  }

  void dispose() {
    _signalSubscription?.cancel();
    _executionController.close();
    signalGenerator.dispose();
  }
}
