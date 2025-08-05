// lib/widgets/panel/pending_orders_panel.dart
import 'package:flutter/material.dart';

class PendingOrdersPanel extends StatelessWidget {
  final List<Map<String, dynamic>> pendingOrders;

  const PendingOrdersPanel({super.key, this.pendingOrders = const []});

  @override
  Widget build(BuildContext context) {
    if (pendingOrders.isEmpty) {
      return Card(
        color: Colors.grey[900],
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay órdenes pendientes', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return Card(
      color: Colors.grey[900],
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('🕒 Órdenes Pendientes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          ...pendingOrders.map((order) {
            return ListTile(
              title: Text('${order['order_type']} ${order['volume']} ${order['symbol']}'),
              subtitle: Text('Price: ${order['price']}, SL: ${order['sl']}, TP: ${order['tp']}'),
            );
          }).toList(),
        ],
      ),
    );
  }
}