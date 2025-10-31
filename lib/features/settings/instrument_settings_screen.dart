import 'package:flutter/material.dart';
import '../../models/instrument.dart';
import '../../services/instrument_settings_service.dart';

class InstrumentSettingsScreen extends StatefulWidget {
  final InstrumentSettingsService settingsService;

  const InstrumentSettingsScreen({
    super.key,
    required this.settingsService,
  });

  @override
  State<InstrumentSettingsScreen> createState() => _InstrumentSettingsScreenState();
}

class _InstrumentSettingsScreenState extends State<InstrumentSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Instrument Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Enable/Disable Automated Trading',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select which instruments to trade automatically. Risk parameters apply to all enabled instruments.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ...widget.settingsService.instruments.map((instrument) {
            return _buildInstrumentCard(instrument);
          }),
        ],
      ),
    );
  }

  Widget _buildInstrumentCard(Instrument instrument) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        instrument.symbol,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        instrument.name,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: instrument.isEnabled,
                  onChanged: (value) async {
                    await widget.settingsService.toggleInstrument(
                      instrument.symbol,
                      value,
                    );
                    setState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            _buildInfoRow('Tick Size', '\$${instrument.tickSize.toStringAsFixed(2)}'),
            _buildInfoRow('Tick Value', '\$${instrument.tickValue.toStringAsFixed(2)}'),
            _buildInfoRow('Margin', '\$${instrument.marginRequirement.toStringAsFixed(0)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
