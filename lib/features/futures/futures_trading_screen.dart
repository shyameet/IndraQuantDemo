import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/ninjatrader_service.dart';
import '../../services/futures_signal_service.dart';
import '../../services/crosstrade_service.dart';

// Providers
final ninjaTraderServiceProvider = Provider<NinjaTraderService>((ref) {
  final service = NinjaTraderService();
  ref.onDispose(() => service.dispose());
  return service;
});

final futuresSignalServiceProvider = Provider<FuturesSignalService>((ref) {
  final service = FuturesSignalService();
  ref.onDispose(() => service.dispose());
  return service;
});

final crossTradeServiceProvider = Provider<CrossTradeService>((ref) {
  final service = CrossTradeService();
  ref.onDispose(() => service.dispose());
  return service;
});

final isMonitoringProvider = StateProvider<bool>((ref) => false);

class FuturesTradingScreen extends ConsumerStatefulWidget {
  const FuturesTradingScreen({super.key});

  @override
  ConsumerState<FuturesTradingScreen> createState() => _FuturesTradingScreenState();
}

class _FuturesTradingScreenState extends ConsumerState<FuturesTradingScreen> {
  @override
  void initState() {
    super.initState();
    _setupSignalListener();
  }

  void _setupSignalListener() {
    Future.delayed(Duration.zero, () {
      final signalService = ref.read(futuresSignalServiceProvider);
      final ninjaService = ref.read(ninjaTraderServiceProvider);

      // Listen for signals and place orders
      signalService.signalStream.listen((signal) {
        if (mounted) {
          _handleSignal(signal, ninjaService);
        }
      });
    });
  }

  Future<void> _handleSignal(FuturesSignal signal, NinjaTraderService ninjaService) async {
    // Check if we can trade this instrument
    if (!ninjaService.canTrade(signal.instrument)) {
      print('⚠️ Cannot trade ${signal.instrument} - max trades reached');
      return;
    }

    // Place order
    final result = await ninjaService.placeMarketOrder(
      instrument: signal.instrument,
      action: signal.action,
      signalReason: signal.reason,
    );

    if (mounted) {
      // Show snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? '✅ ${signal.action} ${signal.instrument} - ${result.message}'
                : '❌ Order failed - ${result.message}',
          ),
          backgroundColor: result.success ? Colors.green.shade700 : Colors.red.shade700,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _startMonitoring() async {
    final ninjaService = ref.read(ninjaTraderServiceProvider);
    
    // Test NinjaTrader connection first
    print('\n🔌 Testing NinjaTrader connection before starting...');
    final isConnected = await ninjaService.testConnection();
    
    if (!isConnected) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Cannot connect to NinjaTrader! Please ensure it is running and API is enabled.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
      return;
    }
    
    // Connection successful - start monitoring
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Connected to NinjaTrader! Starting monitoring...'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
    
    final signalService = ref.read(futuresSignalServiceProvider);
    signalService.startMonitoring();
    ref.read(isMonitoringProvider.notifier).state = true;

    print('\n=== FUTURES TRADING STARTED ===');
    print('NinjaTrader: CONNECTED');
    print('Monitoring: MNQ, MES');
    print('Max trades per instrument: 3');
    print('Signal check: Every 10 seconds');
  }

  void _stopMonitoring() {
    final signalService = ref.read(futuresSignalServiceProvider);
    signalService.stopMonitoring();
    ref.read(isMonitoringProvider.notifier).state = false;

    print('\n=== FUTURES TRADING STOPPED ===');
  }

  Future<void> _sendTestOrder() async {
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

    // Send test order: BUY 1 MNQ with SL=10 ticks, TP=20 ticks
    final response = await crossTradeService.sendTestOrder(
      symbol: 'MNQ',
      action: 'BUY',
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
    final isMonitoring = ref.watch(isMonitoringProvider);
    final ninjaService = ref.watch(ninjaTraderServiceProvider);
    final stats = ninjaService.getTradeStats();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Futures Trading - NinjaTrader'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Live NinjaTrader Integration Test - MNQ & MES Micro Futures',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Status Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: isMonitoring ? Colors.green : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isMonitoring ? 'Monitoring Active' : 'Monitoring Stopped',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Instruments: MNQ (Micro Nasdaq), MES (Micro S&P 500)',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Signal Check: Every 10 seconds',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Trade Stats
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'MNQ Trades',
                    value: '${stats['MNQ_trades']}/${NinjaTraderService.maxTradesPerDay}',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatCard(
                    label: 'MES Trades',
                    value: '${stats['MES_trades']}/${NinjaTraderService.maxTradesPerDay}',
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Test Order Button (CrossTrade)
            Card(
              elevation: 2,
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.science, color: Colors.orange.shade700),
                        const SizedBox(width: 12),
                        const Text(
                          'CrossTrade Test',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Send test order to NinjaTrader via CrossTrade bridge',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _sendTestOrder(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.orange,
                      ),
                      icon: const Icon(Icons.send),
                      label: const Text(
                        'Send Test Order (MNQ BUY)',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Start/Stop Button
            FilledButton.icon(
              onPressed: () {
                if (isMonitoring) {
                  _stopMonitoring();
                } else {
                  _startMonitoring();
                }
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: isMonitoring ? Colors.red : Colors.green,
              ),
              icon: Icon(isMonitoring ? Icons.stop : Icons.play_arrow),
              label: Text(
                isMonitoring ? 'Stop Monitoring' : 'Start Monitoring',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),

            // CrossTrade Response Log
            Card(
              elevation: 2,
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
                          return Text(
                            'No orders sent yet. Click "Send Test Order" to test CrossTrade connection.',
                            style: TextStyle(color: Colors.grey.shade600),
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
            const SizedBox(height: 20),

            // Order Log
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order Log',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<OrderLog>(
                      stream: ninjaService.orderLogStream,
                      builder: (context, snapshot) {
                        final logs = ninjaService.orderLogs;
                        
                        if (logs.isEmpty) {
                          return Text(
                            'No orders yet. Start monitoring to generate signals.',
                            style: TextStyle(color: Colors.grey.shade600),
                          );
                        }

                        return Column(
                          children: logs.reversed.take(10).map((log) {
                            return _OrderLogItem(log: log);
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color.withValues(red: color.red * 0.8, green: color.green * 0.8, blue: color.blue * 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderLogItem extends StatelessWidget {
  final OrderLog log;

  const _OrderLogItem({required this.log});

  @override
  Widget build(BuildContext context) {
    final statusColor = log.status == 'FILLED'
        ? Colors.green
        : log.status == 'SENT'
            ? Colors.blue
            : Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  log.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: statusColor.withValues(red: statusColor.red * 0.8, green: statusColor.green * 0.8, blue: statusColor.blue * 0.8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                log.formattedTime,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const Spacer(),
              Text(
                '${log.action} ${log.instrument}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            log.message,
            style: const TextStyle(fontSize: 13),
          ),
          if (log.signalReason.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Reason: ${log.signalReason}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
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
                  'Request:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  jsonEncode(response.orderPayload),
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
