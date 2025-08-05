// lib/widgets/panel/account_info.dart
import 'package:flutter/material.dart';
import '../shared/custom_card.dart'; // ✅ Importa CustomCard

class AccountInfoWidget extends StatelessWidget {
  final Map<String, dynamic> account;

  const AccountInfoWidget({super.key, required this.account});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🏦 Cuenta', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Balance: \$${account['balance']?.toStringAsFixed(2) ?? 'N/A'}'),
          Text('Equity: \$${account['equity']?.toStringAsFixed(2) ?? 'N/A'}'),
          Text('Profit: \$${account['profit']?.toStringAsFixed(2) ?? 'N/A'}'),
        ],
      ),
    );
  }
}