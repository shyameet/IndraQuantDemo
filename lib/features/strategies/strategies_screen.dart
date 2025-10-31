import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/strategies_providers.dart';

class StrategiesScreen extends ConsumerStatefulWidget {
  const StrategiesScreen({super.key});

  @override
  ConsumerState<StrategiesScreen> createState() => _StrategiesScreenState();
}

class _StrategiesScreenState extends ConsumerState<StrategiesScreen> {
  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final savedStrategy = await StrategiesPreferences.loadStrategy();
    if (savedStrategy != null) {
      ref.read(selectedStrategyProvider.notifier).state = savedStrategy;
    }

    final sessions = await StrategiesPreferences.loadSessions();
    ref.read(asianSessionProvider.notifier).state = sessions['asian']!;
    ref.read(londonSessionProvider.notifier).state = sessions['london']!;
    ref.read(newYorkSessionProvider.notifier).state = sessions['newYork']!;
  }

  Future<void> _saveSelection() async {
    final selectedStrategy = ref.read(selectedStrategyProvider);
    final asian = ref.read(asianSessionProvider);
    final london = ref.read(londonSessionProvider);
    final newYork = ref.read(newYorkSessionProvider);

    await StrategiesPreferences.saveStrategy(selectedStrategy);
    await StrategiesPreferences.saveSessions(
      asian: asian,
      london: london,
      newYork: newYork,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Strategy saved'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strategies = ref.watch(strategiesListProvider);
    final selectedStrategy = ref.watch(selectedStrategyProvider);
    final asianSession = ref.watch(asianSessionProvider);
    final londonSession = ref.watch(londonSessionProvider);
    final newYorkSession = ref.watch(newYorkSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Strategies'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Strategy cards
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 600;
                      if (isWide) {
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: strategies.map((strategy) {
                            return SizedBox(
                              width: (constraints.maxWidth - 16) / 2,
                              child: _StrategyCard(
                                strategy: strategy,
                                isSelected: selectedStrategy == strategy.id,
                                riskColor: _getRiskColor(strategy.riskLevel),
                                onTap: () {
                                  ref.read(selectedStrategyProvider.notifier).state = strategy.id;
                                },
                              ),
                            );
                          }).toList(),
                        );
                      } else {
                        return Column(
                          children: strategies.map((strategy) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: _StrategyCard(
                                strategy: strategy,
                                isSelected: selectedStrategy == strategy.id,
                                riskColor: _getRiskColor(strategy.riskLevel),
                                onTap: () {
                                  ref.read(selectedStrategyProvider.notifier).state = strategy.id;
                                },
                              ),
                            );
                          }).toList(),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  // Algo Settings section
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.settings, color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 12),
                              Text(
                                'Algo Settings',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _SettingToggle(
                            icon: Icons.access_time,
                            label: 'Trade 24/7',
                            subtitle: 'Monitor markets around the clock',
                            value: asianSession,
                            onChanged: (value) {
                              ref.read(asianSessionProvider.notifier).state = value;
                            },
                          ),
                          const SizedBox(height: 16),
                          _SettingToggle(
                            icon: Icons.notifications_active,
                            label: 'Signal Alerts',
                            subtitle: 'Get notified of trading opportunities',
                            value: londonSession,
                            onChanged: (value) {
                              ref.read(londonSessionProvider.notifier).state = value;
                            },
                          ),
                          const SizedBox(height: 16),
                          _SettingToggle(
                            icon: Icons.auto_awesome,
                            label: 'Auto-Execute',
                            subtitle: 'Automatically execute detected signals',
                            value: newYorkSession,
                            onChanged: (value) {
                              ref.read(newYorkSessionProvider.notifier).state = value;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // Save button (sticky at bottom)
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: FilledButton.icon(
                onPressed: _saveSelection,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Save Configuration'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StrategyCard extends StatelessWidget {
  final Strategy strategy;
  final bool isSelected;
  final Color riskColor;
  final VoidCallback onTap;

  const _StrategyCard({
    required this.strategy,
    required this.isSelected,
    required this.riskColor,
    required this.onTap,
  });

  Color _getDarkerColor(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - 0.3).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: Card(
          elevation: isSelected ? 4 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strategy.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Radio<bool>(
                    value: true,
                    groupValue: isSelected,
                    onChanged: (_) => onTap(),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                strategy.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: riskColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: riskColor, width: 1),
                    ),
                    child: Text(
                      'Risk: ${strategy.riskLevel}',
                      style: TextStyle(
                        color: _getDarkerColor(riskColor),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    strategy.performance,
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _SettingToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: value ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: value ? Theme.of(context).colorScheme.primary : Colors.grey.shade600,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: value ? Theme.of(context).colorScheme.primary : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            materialTapTargetSize: MaterialTapTargetSize.padded,
          ),
        ],
      ),
    );
  }
}
