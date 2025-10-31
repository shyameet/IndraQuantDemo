import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/crosstrade_service.dart';
import '../../services/signal_generator_service.dart';
import '../../services/automated_trading_service.dart';
import '../../services/trade_history_service.dart';
import '../../services/risk_management_service.dart';
import '../../providers/settings_providers.dart';

// Providers
final crossTradeServiceProvider = Provider<CrossTradeService>((ref) {
  final service = CrossTradeService();
  ref.onDispose(() => service.dispose());
  return service;
});

final signalGeneratorProvider = Provider<SignalGeneratorService>((ref) {
  final service = SignalGeneratorService();
  ref.onDispose(() => service.dispose());
  return service;
});

final tradeHistoryServiceProvider = Provider<TradeHistoryService>((ref) {
  final service = TradeHistoryService();
  ref.onDispose(() => service.dispose());
  return service;
});

final riskManagementServiceProvider = Provider<RiskManagementService>((ref) {
  final service = RiskManagementService();
  service.initialize();
  ref.onDispose(() => service.dispose());
  return service;
});

final automatedTradingProvider = Provider<AutomatedTradingService>((ref) {
  final crossTrade = ref.watch(crossTradeServiceProvider);
  final signalGenerator = ref.watch(signalGeneratorProvider);
  final tradeHistory = ref.watch(tradeHistoryServiceProvider);
  final riskManagement = ref.watch(riskManagementServiceProvider);
  final instrumentSettings = ref.watch(instrumentSettingsServiceProvider);
  final service = AutomatedTradingService(
    signalGenerator: signalGenerator,
    crossTradeService: crossTrade,
    tradeHistoryService: tradeHistory,
    riskManagementService: riskManagement,
    instrumentSettingsService: instrumentSettings,
  );
  ref.onDispose(() => service.dispose());
  return service;
});

final selectedInstrumentProvider = StateProvider<String>((ref) => 'MNQ');
final isAutomatedTradingActiveProvider = StateProvider<bool>((ref) => false);

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isConnected = false;
  String _connectionStatus = 'Not tested';

  Future<void> _testConnection() async {
    final crossTradeService = ref.read(crossTradeServiceProvider);
    
    setState(() {
      _connectionStatus = 'Testing...';
    });

    final isConnected = await crossTradeService.testConnection();
    
    setState(() {
      _isConnected = isConnected;
      _connectionStatus = isConnected ? 'Ready' : 'Invalid URL';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isConnected
                ? '✅ CrossTrade webhook is ready!\nSend a test order to verify NinjaTrader connection.'
                : '❌ Invalid webhook URL configuration.',
          ),
          backgroundColor: isConnected ? Colors.green.shade700 : Colors.red.shade700,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _sendTestOrder(String symbol, String action) async {
    final crossTradeService = ref.read(crossTradeServiceProvider);
    
    print('\n🧪 Sending test order via CrossTrade...');
    
    // Show loading
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📤 Sending test order to CrossTrade...'),
          duration: Duration(seconds: 2),
        ),
      );
    }

    // Send test order with SL=10 ticks, TP=20 ticks
    final response = await crossTradeService.sendTestOrder(
      symbol: symbol,
      action: action,
      quantity: 1,
      stopLossTicks: 10,
      takeProfitTicks: 20,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.success
                ? '✅ Order sent! Check NinjaTrader for confirmation'
                : '❌ Order failed: ${response.errorMessage ?? 'Connection error'}',
          ),
          backgroundColor: response.success ? Colors.green.shade700 : Colors.red.shade700,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedInstrument = ref.watch(selectedInstrumentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Futures Trading - CrossTrade'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3), width: 2),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 24),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NinjaTrader Integration via CrossTrade',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Test orders for MNQ & MES micro futures',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Connection Status Card
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isConnected ? Icons.check_circle : Icons.circle_outlined,
                          color: _isConnected ? Colors.green : Colors.grey,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'CrossTrade Webhook',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Status: $_connectionStatus',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Note: Webhook is always ready. Actual connection to NinjaTrader is verified when you send an order.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _testConnection,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text(
                        'Verify Webhook URL',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Automated Trading Card
            _AutomatedTradingCard(),
            const SizedBox(height: 24),

            // Performance Statistics Card
            _PerformanceStatisticsCard(),
            const SizedBox(height: 24),

            // Instrument Selection (Manual Testing)
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Instrument',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _InstrumentButton(
                            label: 'MNQ',
                            subtitle: 'Micro Nasdaq',
                            isSelected: selectedInstrument == 'MNQ',
                            onTap: () {
                              ref.read(selectedInstrumentProvider.notifier).state = 'MNQ';
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _InstrumentButton(
                            label: 'MES',
                            subtitle: 'Micro S&P 500',
                            isSelected: selectedInstrument == 'MES',
                            onTap: () {
                              ref.read(selectedInstrumentProvider.notifier).state = 'MES';
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Test Order Buttons
            Card(
              elevation: 3,
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.science, color: Colors.orange.shade700, size: 24),
                        const SizedBox(width: 12),
                        const Text(
                          'Send Test Order',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Order: 1 contract with SL=10 ticks, TP=20 ticks',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _sendTestOrder(selectedInstrument, 'BUY'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.green,
                            ),
                            icon: const Icon(Icons.trending_up),
                            label: Text(
                              'BUY $selectedInstrument',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _sendTestOrder(selectedInstrument, 'SELL'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.red,
                            ),
                            icon: const Icon(Icons.trending_down),
                            label: Text(
                              'SELL $selectedInstrument',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // CrossTrade Response Log
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CrossTrade Response Log',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<CrossTradeResponse>(
                      stream: ref.watch(crossTradeServiceProvider).orderResponseStream,
                      builder: (context, snapshot) {
                        final responses = ref.watch(crossTradeServiceProvider).orderHistory;
                        
                        if (responses.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'No orders sent yet. Click "BUY" or "SELL" to test CrossTrade connection.',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          );
                        }

                        return Column(
                          children: responses.reversed.take(5).map((response) {
                            return _CrossTradeResponseItem(response: response);
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstrumentButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _InstrumentButton({
    required this.label,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CrossTradeResponseItem extends StatelessWidget {
  final CrossTradeResponse response;

  const _CrossTradeResponseItem({required this.response});

  @override
  Widget build(BuildContext context) {
    final statusColor = response.success ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: response.success ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: response.success ? Colors.green.shade200 : Colors.red.shade200,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  response.success ? 'SUCCESS' : 'FAILED',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor.withValues(red: statusColor.red * 0.7, green: statusColor.green * 0.7, blue: statusColor.blue * 0.7),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                response.formattedTime,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const Spacer(),
              Text(
                '${response.action} ${response.symbol}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Request Payload:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'command=PLACE;\n'
                  'account=sim101;\n'
                  'instrument=${response.symbol};\n'
                  'action=${response.action};\n'
                  'qty=${response.quantity};\n'
                  'order_type=MARKET;\n'
                  'tif=DAY;',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Response:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  response.success
                      ? 'Status: ${response.statusCode}\n${response.responseBody}'
                      : 'Error: ${response.errorMessage ?? 'Connection failed'}',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: response.success ? Colors.green.shade800 : Colors.red.shade800,
                  ),
                ),
              ],
            ),
          ),
          if (response.success) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Order sent to NinjaTrader - Check your platform for fill confirmation',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class _AutomatedTradingCard extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AutomatedTradingCard> createState() => _AutomatedTradingCardState();
}

class _AutomatedTradingCardState extends ConsumerState<_AutomatedTradingCard> {
  final List<TradingSignal> _recentSignals = [];
  final List<TradeExecution> _recentExecutions = [];

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  void _setupListeners() {
    Future.delayed(Duration.zero, () {
      final automatedTrading = ref.read(automatedTradingProvider);

      // Listen to signals
      automatedTrading.signalGenerator.signalStream.listen((signal) {
        if (mounted) {
          setState(() {
            _recentSignals.insert(0, signal);
            if (_recentSignals.length > 5) _recentSignals.removeLast();
          });
        }
      });

      // Listen to executions
      automatedTrading.executionStream.listen((execution) {
        if (mounted) {
          setState(() {
            _recentExecutions.insert(0, execution);
            if (_recentExecutions.length > 5) _recentExecutions.removeLast();
          });
        }
      });
    });
  }

  void _toggleAutomatedTrading() {
    final automatedTrading = ref.read(automatedTradingProvider);
    final isActive = ref.read(isAutomatedTradingActiveProvider);

    if (isActive) {
      automatedTrading.stop();
      ref.read(isAutomatedTradingActiveProvider.notifier).state = false;
    } else {
      automatedTrading.start();
      ref.read(isAutomatedTradingActiveProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = ref.watch(isAutomatedTradingActiveProvider);
    final automatedTrading = ref.watch(automatedTradingProvider);
    final status = automatedTrading.getStatus();

    return Card(
      elevation: 3,
      color: isActive ? Colors.green.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  isActive ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                  color: isActive ? Colors.green : Colors.grey,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Automated Trading',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isActive ? Colors.green.shade900 : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isActive ? 'Active - Monitoring for signals' : 'Inactive',
                        style: TextStyle(
                          fontSize: 14,
                          color: isActive ? Colors.green.shade700 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Strategy Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Strategy: EMA9/EMA21 Crossover',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Instruments: MNQ, MES • Max trades: ${status['maxTradesPerDay']}/day',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Stats
            Row(
              children: [
                Expanded(
                  child: _StatBox(
                    label: 'MNQ Trades',
                    value: '${status['dailyTrades']['MNQ']}/${status['maxTradesPerDay']}',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBox(
                    label: 'MES Trades',
                    value: '${status['dailyTrades']['MES']}/${status['maxTradesPerDay']}',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBox(
                    label: 'Total Orders',
                    value: '${status['totalExecutions']}',
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Start/Stop Button
            FilledButton.icon(
              onPressed: _toggleAutomatedTrading,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: isActive ? Colors.red : Colors.green,
              ),
              icon: Icon(isActive ? Icons.stop : Icons.play_arrow),
              label: Text(
                isActive ? 'Stop Automated Trading' : 'Start Automated Trading',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            
            // Recent Signals
            if (_recentSignals.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Recent Signals',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),
              ..._recentSignals.map((signal) => _SignalItem(signal: signal)),
            ],

            // Recent Executions
            if (_recentExecutions.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Recent Executions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),
              ..._recentExecutions.map((execution) => _ExecutionItem(execution: execution)),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color.withValues(red: color.red * 0.8, green: color.green * 0.8, blue: color.blue * 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalItem extends StatelessWidget {
  final TradingSignal signal;

  const _SignalItem({required this.signal});

  @override
  Widget build(BuildContext context) {
    final color = signal.type == SignalType.buy ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            signal.type == SignalType.buy ? Icons.trending_up : Icons.trending_down,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${signal.type.name.toUpperCase()} ${signal.instrument}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color.withValues(red: color.red * 0.8, green: color.green * 0.8, blue: color.blue * 0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  signal.reason,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            signal.formattedTime,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExecutionItem extends StatelessWidget {
  final TradeExecution execution;

  const _ExecutionItem({required this.execution});

  @override
  Widget build(BuildContext context) {
    final color = execution.success ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            execution.success ? Icons.check_circle : Icons.error,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${execution.action} ${execution.instrument}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color.withValues(red: color.red * 0.8, green: color.green * 0.8, blue: color.blue * 0.8),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  execution.message,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            execution.formattedTime,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}


class _PerformanceStatisticsCard extends ConsumerStatefulWidget {
  @override
  ConsumerState<_PerformanceStatisticsCard> createState() => _PerformanceStatisticsCardState();
}

class _PerformanceStatisticsCardState extends ConsumerState<_PerformanceStatisticsCard> {
  @override
  void initState() {
    super.initState();
    _setupListener();
  }

  void _setupListener() {
    Future.delayed(Duration.zero, () {
      final tradeHistory = ref.read(tradeHistoryServiceProvider);
      tradeHistory.tradeUpdateStream.listen((_) {
        if (mounted) setState(() {});
      });
    });
  }

  void _exportTradeHistory() {
    final tradeHistory = ref.read(tradeHistoryServiceProvider);
    final json = tradeHistory.exportToJson();
    
    Clipboard.setData(ClipboardData(text: json));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📋 Trade history copied to clipboard!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tradeHistory = ref.watch(tradeHistoryServiceProvider);
    final stats = tradeHistory.getStatistics();
    final recentTrades = tradeHistory.getRecentTrades(count: 5);

    final winRateColor = stats.winRate >= 50 ? Colors.green : Colors.red;
    final pnlColor = stats.totalProfitLossUsd >= 0 ? Colors.green : Colors.red;

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue.shade700, size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Performance Statistics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _exportTradeHistory,
                  icon: const Icon(Icons.file_download),
                  tooltip: 'Export trade history',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Main Stats
            Row(
              children: [
                Expanded(
                  child: _PerformanceStatBox(
                    label: 'Total Trades',
                    value: '${stats.totalTrades}',
                    subtitle: 'Today: ${stats.todayTrades}',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PerformanceStatBox(
                    label: 'Win Rate',
                    value: '${stats.winRate.toStringAsFixed(1)}%',
                    subtitle: '${stats.winningTrades}W / ${stats.losingTrades}L',
                    color: winRateColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PerformanceStatBox(
                    label: 'Total P&L',
                    value: '\$${stats.totalProfitLossUsd.toStringAsFixed(2)}',
                    subtitle: '${stats.totalProfitLossTicks.toStringAsFixed(1)} ticks',
                    color: pnlColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Additional Stats
            Row(
              children: [
                Expanded(
                  child: _PerformanceStatBox(
                    label: 'Avg Win',
                    value: '${stats.averageWinTicks.toStringAsFixed(1)} ticks',
                    subtitle: '',
                    color: Colors.green,
                    compact: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PerformanceStatBox(
                    label: 'Avg Loss',
                    value: '${stats.averageLossTicks.toStringAsFixed(1)} ticks',
                    subtitle: '',
                    color: Colors.red,
                    compact: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PerformanceStatBox(
                    label: 'Profit Factor',
                    value: stats.profitFactor.toStringAsFixed(2),
                    subtitle: '',
                    color: stats.profitFactor >= 1.5 ? Colors.green : Colors.orange,
                    compact: true,
                  ),
                ),
              ],
            ),

            // Recent Trades
            if (recentTrades.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Trades',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  Text(
                    'Last 5',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...recentTrades.map((trade) => _TradeHistoryItem(trade: trade)),
            ],

            // No trades message
            if (recentTrades.isEmpty) ...[
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'No trades yet. Start automated trading to see statistics.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PerformanceStatBox extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final bool compact;

  const _PerformanceStatBox({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 10 : 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: compact ? 4 : 6),
          Text(
            value,
            style: TextStyle(
              fontSize: compact ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: color.withValues(red: color.red * 0.8, green: color.green * 0.8, blue: color.blue * 0.8),
            ),
            textAlign: TextAlign.center,
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _TradeHistoryItem extends StatelessWidget {
  final TradeRecord trade;

  const _TradeHistoryItem({required this.trade});

  @override
  Widget build(BuildContext context) {
    Color resultColor;
    IconData resultIcon;

    switch (trade.result) {
      case TradeResult.win:
        resultColor = Colors.green;
        resultIcon = Icons.trending_up;
        break;
      case TradeResult.loss:
        resultColor = Colors.red;
        resultIcon = Icons.trending_down;
        break;
      case TradeResult.breakeven:
        resultColor = Colors.orange;
        resultIcon = Icons.remove;
        break;
      case TradeResult.open:
        resultColor = Colors.blue;
        resultIcon = Icons.pending;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: resultColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: resultColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(resultIcon, color: resultColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${trade.side} ${trade.instrument}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: resultColor.withValues(red: resultColor.red * 0.8, green: resultColor.green * 0.8, blue: resultColor.blue * 0.8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: resultColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        trade.resultString,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: resultColor.withValues(red: resultColor.red * 0.7, green: resultColor.green * 0.7, blue: resultColor.blue * 0.7),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Entry: ${trade.entryPrice.toStringAsFixed(2)} • ${trade.formattedEntryTime}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
                if (trade.result != TradeResult.open) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Exit: ${trade.exitPrice?.toStringAsFixed(2) ?? 'N/A'} • ${trade.formattedExitTime}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trade.result != TradeResult.open)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${trade.profitLossUsd.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: resultColor.withValues(red: resultColor.red * 0.8, green: resultColor.green * 0.8, blue: resultColor.blue * 0.8),
                  ),
                ),
                Text(
                  '${trade.profitLossTicks.toStringAsFixed(1)} ticks',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
