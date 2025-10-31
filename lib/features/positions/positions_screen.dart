import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/positions_provider.dart';
import '../../providers/account_provider.dart';
import '../../services/notification_service.dart';

class PositionsScreen extends ConsumerStatefulWidget {
  const PositionsScreen({super.key});

  @override
  ConsumerState<PositionsScreen> createState() => _PositionsScreenState();
}

class _PositionsScreenState extends ConsumerState<PositionsScreen> {
  @override
  void initState() {
    super.initState();
    _listenToSignals();
  }

  String _formatPrice(double price) {
    // Format prices with commas for readability
    if (price > 1000) {
      return '\$${price.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      )}';
    }
    return '\$${price.toStringAsFixed(2)}';
  }

  void _listenToSignals() {
    // Listen to trading signals
    Future.delayed(Duration.zero, () {
      try {
        final notifier = ref.read(positionsProvider.notifier);
        notifier.signalStream.listen((signal) {
          if (mounted) {
            // Show in-app overlay notification
            NotificationService.showInAppNotification(context, signal);
            
            // Also show snackbar as fallback
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(
                      signal.type == SignalType.buy ? Icons.trending_up : Icons.trending_down,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${signal.type == SignalType.buy ? 'BUY' : 'SELL'} ${signal.symbol}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(signal.reason, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                backgroundColor: signal.type == SignalType.buy ? Colors.green.shade700 : Colors.red.shade700,
                duration: const Duration(seconds: 4),
                behavior: SnackBarBehavior.floating,
              ),
            );
            
            // Try system notification
            NotificationService().showSignalNotification(signal);
          }
        });
      } catch (e) {
        print('Error setting up signal listener: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final positions = ref.watch(positionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Positions'),
        centerTitle: true,
        actions: [
          // Data source indicator
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _DataSourceIndicator(),
          ),
          // Account balance in app bar
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: _AccountBalanceWidget(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Overall PnL Banner
          if (positions.isNotEmpty) _OverallPnLBanner(),
          
          // Live Data Indicator
          if (positions.isNotEmpty) _LiveDataHeader(),
          
          Expanded(
            child: positions.isEmpty
              ? const Center(
                  child: Text(
                    'No active positions.',
                    style: TextStyle(fontSize: 17, color: Colors.grey),
                  ),
                )
              : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 800;
                if (isWide) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: positions.length,
                    itemBuilder: (context, index) {
                      return _PositionCard(position: positions[index]);
                    },
                  );
                } else {
                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: positions.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: _PositionCard(position: positions[index]),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DataSourceIndicator extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final positions = ref.watch(positionsProvider);
    
    if (positions.isEmpty) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green, width: 1),
      ),
      child: const Text(
        '🟢 FUTURES',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
    );
  }
}

class _AccountBalanceWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '\$${account.balance.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          account.totalPnL >= 0 ? '+\$${account.totalPnL.toStringAsFixed(2)}' : '-\$${account.totalPnL.abs().toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 12,
            color: account.totalPnL >= 0 ? Colors.green : Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _OverallPnLBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    final isProfit = account.totalPnL >= 0;
    final color = isProfit ? Colors.green : Colors.red;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isProfit 
            ? [Colors.green.shade600, Colors.green.shade400]
            : [Colors.red.shade600, Colors.red.shade400],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Account Balance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${account.balance.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Total P&L',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${isProfit ? '+' : ''}\$${account.totalPnL.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${isProfit ? '+' : ''}${account.totalPnLPercentage.toStringAsFixed(2)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  final Position position;

  const _PositionCard({required this.position});

  String _formatPrice(double price) {
    // Format crypto prices nicely
    if (price > 1000) {
      return '\$${price.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      )}';
    }
    return '\$${price.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final pnlColor = position.pnl >= 0 ? Colors.green : Colors.red;
    final sideColor = position.side == 'Buy' ? Colors.blue : Colors.orange;
    final bgColor = position.pnl >= 0 
        ? Colors.green.withOpacity(0.03) 
        : Colors.red.withOpacity(0.03);

    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      child: Card(
        elevation: 2,
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Header: Symbol and Side
            Row(
              children: [
                Expanded(
                  child: Text(
                    position.symbol,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: sideColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: sideColor, width: 1.5),
                  ),
                  child: Text(
                    position.side,
                    style: TextStyle(
                      color: sideColor.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Strategy name
            Text(
              'Strategy: ${position.strategy}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
            ),
            const SizedBox(height: 16),

            // Price and Quantity Info
            Row(
              children: [
                Expanded(
                  child: _InfoColumn(
                    label: 'Quantity',
                    value: '${position.quantity}',
                  ),
                ),
                Expanded(
                  child: _InfoColumn(
                    label: 'Entry Price',
                    value: _formatPrice(position.entryPrice),
                  ),
                ),
                Expanded(
                  child: _InfoColumn(
                    label: 'Current Price',
                    value: _formatPrice(position.currentPrice),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // PnL Section
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pnlColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: pnlColor.withOpacity(0.3), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PnL',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatPrice(position.pnl.abs()),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: pnlColor.shade700,
                        ),
                      ),
                      Text(
                        '${position.pnl >= 0 ? '+' : ''}${position.pnlPercentage.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pnlColor.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;

  const _InfoColumn({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}


class _LiveDataHeader extends StatefulWidget {
  @override
  State<_LiveDataHeader> createState() => _LiveDataHeaderState();
}

class _LiveDataHeaderState extends State<_LiveDataHeader> {
  String _lastUpdate = 'Just now';
  DateTime _lastUpdateTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _startUpdateTimer();
  }

  void _startUpdateTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          final diff = DateTime.now().difference(_lastUpdateTime);
          if (diff.inSeconds < 60) {
            _lastUpdate = '${diff.inSeconds}s ago';
          } else {
            _lastUpdate = '${diff.inMinutes}m ago';
          }
        });
        _startUpdateTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.circle, color: Colors.green, size: 8),
          const SizedBox(width: 8),
          const Text(
            'Live Market Data',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.green,
            ),
          ),
          const Spacer(),
          Text(
            'Last updated: $_lastUpdate',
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
