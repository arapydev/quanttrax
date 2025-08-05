// lib/widgets/panel/order_panel.dart
import 'package:flutter/material.dart';
import '../shared/custom_card.dart';
import 'price_ladder.dart';

class OrderPanelWidget extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onBuy;
  final VoidCallback onSell;
  final VoidCallback onFlatten;
  final VoidCallback onBreakeven;
  final VoidCallback onTrailStop;

  const OrderPanelWidget({
    super.key,
    required this.data,
    required this.onBuy,
    required this.onSell,
    required this.onFlatten,
    required this.onBreakeven,
    required this.onTrailStop,
  });

  @override
  Widget build(BuildContext context) {
    final String instrument = data.keys.firstWhere((k) => k != 'account', orElse: () => 'EURUSD');
    final Map<String, dynamic> instData = data[instrument] ?? {};
    final double bid = instData['bid'] ?? 0.0;
    final double ask = instData['ask'] ?? 0.0;

    return CustomCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🔹 $instrument', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Bid: ${bid.toStringAsFixed(5)}', style: const TextStyle(color: Colors.green)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Ask: ${ask.toStringAsFixed(5)}', style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // --- Price Ladder ---
          Expanded(
            child: PriceLadder(
              bid: bid,
              ask: ask,
              lastPrice: (bid + ask) / 2,
              onBuy: onBuy,
              onSell: onSell,
            ),
          ),

          const SizedBox(height: 12),

          // --- Botones ---
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: onBuy,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('🟢 BUY'),
              ),
              ElevatedButton(
                onPressed: onSell,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('🔴 SELL'),
              ),
              ElevatedButton(
                onPressed: onFlatten,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey),
                child: const Text('⏹️ Flatten'),
              ),
              ElevatedButton(
                onPressed: onBreakeven,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text('🔄 BE +1'),
              ),
              ElevatedButton(
                onPressed: onTrailStop,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                child: const Text('🎯 TS +1'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}