import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Documentation'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            context,
            title: 'Getting Started',
            icon: Icons.play_circle_outline,
            items: [
              HelpItem(
                title: 'Quick Start Guide',
                description: 'Learn the basics in 5 minutes',
                onTap: () => _showHelpDialog(context, 'Quick Start', _quickStartContent),
              ),
              HelpItem(
                title: 'Enable Instruments',
                description: 'Configure which futures to trade',
                onTap: () => _showHelpDialog(context, 'Instruments', _instrumentsContent),
              ),
              HelpItem(
                title: 'Risk Settings',
                description: 'Set up stop loss and limits',
                onTap: () => _showHelpDialog(context, 'Risk Settings', _riskContent),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'Trading',
            icon: Icons.trending_up,
            items: [
              HelpItem(
                title: 'Automated Trading',
                description: 'How the EMA strategy works',
                onTap: () => _showHelpDialog(context, 'Strategy', _strategyContent),
              ),
              HelpItem(
                title: 'Manual Orders',
                description: 'Send test orders manually',
                onTap: () => _showHelpDialog(context, 'Manual Orders', _manualOrdersContent),
              ),
              HelpItem(
                title: 'Position Management',
                description: 'Monitor and close positions',
                onTap: () => _showHelpDialog(context, 'Positions', _positionsContent),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'Safety & Risk',
            icon: Icons.security,
            items: [
              HelpItem(
                title: 'Demo vs Live Mode',
                description: 'Understanding trading modes',
                onTap: () => _showHelpDialog(context, 'Trading Modes', _modesContent),
              ),
              HelpItem(
                title: 'Risk Limits',
                description: 'How limits protect your account',
                onTap: () => _showHelpDialog(context, 'Risk Limits', _limitsContent),
              ),
              HelpItem(
                title: 'Emergency Stop',
                description: 'How to stop all trading',
                onTap: () => _showHelpDialog(context, 'Emergency Stop', _emergencyContent),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            title: 'Technical',
            icon: Icons.settings,
            items: [
              HelpItem(
                title: 'NinjaTrader Setup',
                description: 'Connect to NinjaTrader',
                onTap: () => _showHelpDialog(context, 'NinjaTrader', _ninjaTraderContent),
              ),
              HelpItem(
                title: 'CrossTrade Webhook',
                description: 'Configure webhook connection',
                onTap: () => _showHelpDialog(context, 'CrossTrade', _crossTradeContent),
              ),
              HelpItem(
                title: 'Troubleshooting',
                description: 'Common issues and solutions',
                onTap: () => _showHelpDialog(context, 'Troubleshooting', _troubleshootingContent),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Card(
            color: Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.warning_amber, size: 48, color: Colors.orange.shade700),
                  const SizedBox(height: 12),
                  const Text(
                    'Risk Disclaimer',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Trading futures involves substantial risk of loss. '
                    'Only trade with capital you can afford to lose. '
                    'Past performance does not guarantee future results.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<HelpItem> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => _buildHelpItem(context, item)),
      ],
    );
  }

  Widget _buildHelpItem(BuildContext context, HelpItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item.title),
        subtitle: Text(item.description),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: item.onTap,
      ),
    );
  }

  void _showHelpDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(content),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Help content
  static const String _quickStartContent = '''
1. Go to Settings → Instruments
2. Enable the futures you want to trade
3. Go to Settings → Risk Management
4. Configure your risk parameters
5. Return to Dashboard
6. Click "Start Automated Trading"
7. Monitor your positions and performance

Always start in Demo Mode to test without risk!
''';

  static const String _instrumentsContent = '''
Supported Instruments:
• MNQ - Micro E-mini Nasdaq-100
• MES - Micro E-mini S&P 500
• MYM - Micro E-mini Dow
• M2K - Micro E-mini Russell 2000

Toggle instruments ON/OFF in Settings → Instruments.
Each instrument can generate up to 3 trades per day.
''';

  static const String _riskContent = '''
Risk Parameters:
• Stop Loss: Points to exit losing trades
• Take Profit: Points to exit winning trades
• Max Risk per Trade: Dollar limit per trade
• Daily Max Loss: Total loss limit per day
• Max Trades per Day: Trade count limit

All limits are enforced automatically.
Trading stops if daily max loss is hit.
''';

  static const String _strategyContent = '''
EMA Crossover Strategy:
• Monitors EMA9 and EMA21 indicators
• BUY when EMA9 crosses above EMA21
• SELL when EMA9 crosses below EMA21
• Checks every 60 seconds (1-min bars)
• Independent signals per instrument

Strategy runs automatically when enabled.
''';

  static const String _manualOrdersContent = '''
Send Manual Orders:
1. Go to Dashboard
2. Select instrument (MNQ, MES, etc.)
3. Click BUY or SELL button
4. Order sent to NinjaTrader via CrossTrade

Manual orders bypass automation limits.
Use for testing or manual intervention.
''';

  static const String _positionsContent = '''
Position Management:
• View all open positions in Positions tab
• See real-time P&L updates
• Filter by instrument
• Export trade history

Positions are tracked automatically.
Close positions in NinjaTrader.
''';

  static const String _modesContent = '''
Demo Mode (Default):
• All trades are simulated
• No real money at risk
• Perfect for testing
• Green indicator

Live Mode:
• Real orders to broker
• Real money at risk
• Requires confirmation code
• Red indicator

Always test in Demo Mode first!
''';

  static const String _limitsContent = '''
Risk Limits Protection:
• Daily Max Loss: Stops all trading
• Max Trades per Day: Per instrument limit
• Max Risk per Trade: Position size limit

When limit is hit:
• Trading stops automatically
• Visual alert displayed
• Manual override available
• Resets next trading day

Limits protect your account from excessive losses.
''';

  static const String _emergencyContent = '''
Emergency Stop:
1. Go to Dashboard
2. Click "Stop Automated Trading"
3. All signal generation stops
4. No new orders will be sent

Existing positions remain open.
Close positions manually in NinjaTrader.

For immediate stop, close the app.
''';

  static const String _ninjaTraderContent = '''
NinjaTrader Setup:
1. Install NinjaTrader 8
2. Open SIM account (for testing)
3. Start NinjaTrader
4. Ensure connection is active

NinjaTrader must be running for orders to execute.
Use SIM account for testing.
''';

  static const String _crossTradeContent = '''
CrossTrade Webhook:
1. Sign up at crosstrade.io
2. Get your API key
3. Configure webhook URL
4. Test connection in Dashboard

For web browsers, use relay server to bypass CORS.
See RELAY_SERVER_SETUP.md for details.
''';

  static const String _troubleshootingContent = '''
Common Issues:

No Signals Generated:
• Check instruments are enabled
• Verify automated trading is started
• Wait for EMA crossover

Orders Not Executing:
• Verify NinjaTrader is running
• Check CrossTrade connection
• Confirm API key is correct

Connection Errors:
• Check internet connection
• Restart relay server (if using web)
• Verify webhook URL

For more help, check documentation files in project folder.
''';
}

class HelpItem {
  final String title;
  final String description;
  final VoidCallback onTap;

  HelpItem({
    required this.title,
    required this.description,
    required this.onTap,
  });
}
