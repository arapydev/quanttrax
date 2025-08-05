import 'package:flutter/material.dart';

class TradingControls extends StatelessWidget {
  final VoidCallback onFlatten;
  final VoidCallback onBreakeven;
  final VoidCallback onTrailingStop;

  const TradingControls({
    super.key,
    required this.onFlatten,
    required this.onBreakeven,
    required this.onTrailingStop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        children: [
          ElevatedButton(
            onPressed: onFlatten,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey),
            child: const Text('⏹️ Flatten'),
          ),
          ElevatedButton(
            onPressed: onBreakeven,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('🔄 Breakeven +1'),
          ),
          ElevatedButton(
            onPressed: onTrailingStop,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('🎯 Trailing Stop +1'),
          ),
        ],
      ),
    );
  }
}