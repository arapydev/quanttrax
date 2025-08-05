// lib/widgets/panel/history_panel.dart
import 'package:flutter/material.dart';

class HistoryPanel extends StatelessWidget {
  final List<Map<String, dynamic>> history;

  const HistoryPanel({super.key, this.history = const []});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Card(
        color: Colors.grey[900],
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay historial', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return Card(
      color: Colors.grey[900],
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('📜 Historial de Operaciones', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          ...history.map((trade) {
            final color = trade['profit'] >= 0 ? Colors.green : Colors.red;
            return ListTile(
              title: Text('${trade['symbol']} ${trade['type']} ${trade['volume']}'),
              subtitle: Text('Entry: ${trade['open_price']} → Exit: ${trade['close_price']}'),
              trailing: Text('${trade['profit']?.toStringAsFixed(2)}', style: TextStyle(color: color)),
            );
          }).toList(),
        ],
      ),
    );
  }
}