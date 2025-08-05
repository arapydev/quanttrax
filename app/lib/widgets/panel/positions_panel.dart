// lib/widgets/panel/positions_panel.dart
import 'package:flutter/material.dart';

class PositionsPanel extends StatelessWidget {
  final List<Map<String, dynamic>> positions;

  const PositionsPanel({super.key, this.positions = const []});

  @override
  Widget build(BuildContext context) {
    if (positions.isEmpty) {
      return Card(
        color: Colors.grey[900],
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay posiciones abiertas', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return Card(
      color: Colors.grey[900],
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('🟢 Posiciones Abiertas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          ...positions.map((pos) {
            final color = pos['type'] == 'BUY' ? Colors.green : Colors.red;
            return ListTile(
              title: Text('${pos['type']} ${pos['volume']} ${pos['symbol']}'),
              subtitle: Text('Entry: ${pos['price_open']}, SL: ${pos['sl']}, TP: ${pos['tp']}'),
              trailing: Text('${pos['profit']?.toStringAsFixed(2)}', style: TextStyle(color: color)),
            );
          }).toList(),
        ],
      ),
    );
  }
}