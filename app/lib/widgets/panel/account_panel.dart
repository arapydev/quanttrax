// lib/widgets/panel/account_panel.dart
import 'package:flutter/material.dart';

class AccountPanel extends StatelessWidget {
  final Map<String, dynamic>? account;

  const AccountPanel({super.key, this.account});

  @override
  Widget build(BuildContext context) {
    final data = account ?? {};
    return Card(
      color: Colors.grey[900],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📊 Cuenta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildRow('Saldo', data['balance']?.toStringAsFixed(2) ?? '-'),
            _buildRow('Equity', data['equity']?.toStringAsFixed(2) ?? '-'),
            _buildRow('Profit', data['profit']?.toStringAsFixed(2) ?? '-'),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}