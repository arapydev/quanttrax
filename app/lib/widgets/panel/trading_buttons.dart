// lib/widgets/panel/trading_buttons.dart
import 'package:flutter/material.dart';

class TradingButtonsWidget extends StatelessWidget {
  final VoidCallback onBuy;
  final VoidCallback onSell;
  final VoidCallback onFlatten;
  final VoidCallback onBreakeven;
  final VoidCallback onTrailStop;

  const TradingButtonsWidget({
    super.key,
    required this.onBuy,
    required this.onSell,
    required this.onFlatten,
    required this.onBreakeven,
    required this.onTrailStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ElevatedButton(
          onPressed: onBuy,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
          ),
          child: const Text('BUY'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: onSell,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          child: const Text('SELL'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: onFlatten,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey,
          ),
          child: const Text('Flatten'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: onBreakeven,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
          ),
          child: const Text('BE +1'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: onTrailStop,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
          ),
          child: const Text('TS +1'),
        ),
      ],
    );
  }
}