import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/risk_management_service.dart';

// Provider
final riskManagementServiceProvider = Provider<RiskManagementService>((ref) {
  final service = RiskManagementService();
  service.initialize();
  ref.onDispose(() => service.dispose());
  return service;
});

class RiskSettingsScreen extends ConsumerStatefulWidget {
  const RiskSettingsScreen({super.key});

  @override
  ConsumerState<RiskSettingsScreen> createState() => _RiskSettingsScreenState();
}

class _RiskSettingsScreenState extends ConsumerState<RiskSettingsScreen> {
  late TextEditingController _maxTradesController;
  late TextEditingController _stopLossController;
  late TextEditingController _takeProfitController;
  late TextEditingController _maxRiskController;
  late TextEditingController _dailyMaxLossController;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(riskManagementServiceProvider).settings;
    
    _maxTradesController = TextEditingController(text: settings.maxTradesPerDay.toString());
    _stopLossController = TextEditingController(text: settings.stopLossTicks.toString());
    _takeProfitController = TextEditingController(text: settings.takeProfitTicks.toString());
    _maxRiskController = TextEditingController(text: settings.maxRiskPerTradeUsd.toString());
    _dailyMaxLossController = TextEditingController(text: settings.dailyMaxLossUsd.toString());
  }

  @override
  void dispose() {
    _maxTradesController.dispose();
    _stopLossController.dispose();
    _takeProfitController.dispose();
    _maxRiskController.dispose();
    _dailyMaxLossController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    try {
      final newSettings = RiskSettings(
        maxTradesPerDay: int.parse(_maxTradesController.text),
        stopLossTicks: int.parse(_stopLossController.text),
        takeProfitTicks: int.parse(_takeProfitController.text),
        maxRiskPerTradeUsd: double.parse(_maxRiskController.text),
        dailyMaxLossUsd: double.parse(_dailyMaxLossController.text),
      );

      await ref.read(riskManagementServiceProvider).updateSettings(newSettings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Risk settings saved successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error saving settings: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _resetToDefaults() {
    setState(() {
      _maxTradesController.text = '3';
      _stopLossController.text = '10';
      _takeProfitController.text = '20';
      _maxRiskController.text = '50.0';
      _dailyMaxLossController.text = '150.0';
    });
  }

  @override
  Widget build(BuildContext context) {
    final riskService = ref.watch(riskManagementServiceProvider);
    final riskStatus = riskService.getRiskStatus();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Risk Management'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Risk Status Card
            _RiskStatusCard(riskStatus: riskStatus),
            const SizedBox(height: 20),

            // Trading Limits Section
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.trending_up, color: Colors.blue.shade700),
                        const SizedBox(width: 12),
                        const Text(
                          'Trading Limits',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    _SettingField(
                      label: 'Max Trades Per Day',
                      controller: _maxTradesController,
                      suffix: 'trades',
                      keyboardType: TextInputType.number,
                      helpText: 'Maximum number of trades allowed per day (1-10)',
                    ),
                    const SizedBox(height: 16),
                    
                    _SettingField(
                      label: 'Daily Max Loss',
                      controller: _dailyMaxLossController,
                      prefix: '\$',
                      suffix: 'USD',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      helpText: 'Trading stops if daily loss reaches this amount',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Order Parameters Section
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.tune, color: Colors.green.shade700),
                        const SizedBox(width: 12),
                        const Text(
                          'Order Parameters',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    _SettingField(
                      label: 'Stop Loss',
                      controller: _stopLossController,
                      suffix: 'ticks',
                      keyboardType: TextInputType.number,
                      helpText: 'Stop loss distance in ticks (5-50)',
                    ),
                    const SizedBox(height: 16),
                    
                    _SettingField(
                      label: 'Take Profit',
                      controller: _takeProfitController,
                      suffix: 'ticks',
                      keyboardType: TextInputType.number,
                      helpText: 'Take profit distance in ticks (10-100)',
                    ),
                    const SizedBox(height: 16),
                    
                    _SettingField(
                      label: 'Max Risk Per Trade',
                      controller: _maxRiskController,
                      prefix: '\$',
                      suffix: 'USD',
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      helpText: 'Maximum risk amount per single trade',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _resetToDefaults,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset to Defaults'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Settings'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Risk Management Info',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Settings persist between app sessions\n'
                    '• Daily limits reset at midnight\n'
                    '• Trading pauses automatically if limits are reached\n'
                    '• Changes apply to new trades immediately',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade700,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskStatusCard extends StatelessWidget {
  final Map<String, dynamic> riskStatus;

  const _RiskStatusCard({required this.riskStatus});

  @override
  Widget build(BuildContext context) {
    final isBlocked = riskStatus['isBlocked'] as bool;
    final dailyPnL = riskStatus['dailyPnL'] as double;
    final dailyTradeCount = riskStatus['dailyTradeCount'] as int;
    final maxTrades = riskStatus['maxTradesPerDay'] as int;
    final remainingTrades = riskStatus['remainingTrades'] as int;
    final remainingLoss = riskStatus['remainingLoss'] as double;

    return Card(
      elevation: 3,
      color: isBlocked ? Colors.red.shade50 : Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isBlocked ? Icons.block : Icons.check_circle,
                  color: isBlocked ? Colors.red : Colors.green,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isBlocked ? 'Trading Paused' : 'Trading Active',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isBlocked ? Colors.red.shade900 : Colors.green.shade900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isBlocked ? 'Daily limits reached' : 'Within risk limits',
                        style: TextStyle(
                          fontSize: 14,
                          color: isBlocked ? Colors.red.shade700 : Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatusMetric(
                    label: 'Trades Today',
                    value: '$dailyTradeCount / $maxTrades',
                    subtitle: '$remainingTrades remaining',
                    color: dailyTradeCount >= maxTrades ? Colors.red : Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatusMetric(
                    label: 'Daily P&L',
                    value: '\$${dailyPnL.toStringAsFixed(2)}',
                    subtitle: '\$${remainingLoss.toStringAsFixed(2)} buffer',
                    color: dailyPnL < 0 ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusMetric extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  const _StatusMetric({
    required this.label,
    required this.value,
    required this.subtitle,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color.withValues(red: color.red * 0.8, green: color.green * 0.8, blue: color.blue * 0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? prefix;
  final String? suffix;
  final TextInputType keyboardType;
  final String helpText;

  const _SettingField({
    required this.label,
    required this.controller,
    this.prefix,
    this.suffix,
    required this.keyboardType,
    required this.helpText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: [
            if (keyboardType == TextInputType.number)
              FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(
            prefixText: prefix,
            suffixText: suffix,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          helpText,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
