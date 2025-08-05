// lib/widgets/panel/price_ladder.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PriceLadder extends StatefulWidget {
  final double bid;
  final double ask;
  final double lastPrice;
  final VoidCallback onBuy;
  final VoidCallback onSell;

  const PriceLadder({
    super.key,
    required this.bid,
    required this.ask,
    required this.lastPrice,
    required this.onBuy,
    required this.onSell,
  });

  @override
  State<PriceLadder> createState() => _PriceLadderState();
}

class _PriceLadderState extends State<PriceLadder> {
  late List<double> priceLevels;

  @override
  void initState() {
    super.initState();
    _generateLevels();
  }

  @override
  void didUpdateWidget(covariant PriceLadder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _generateLevels();
  }

  void _generateLevels() {
    final midPrice = (widget.bid + widget.ask) / 2;
    final pipSize = 0.0001;
    final numLevels = 20;

    final basePrice = (midPrice / pipSize).roundToDouble() * pipSize;

    priceLevels = List.generate(numLevels, (index) {
      final offset = (index - numLevels ~/ 2) * pipSize;
      return basePrice + offset;
    })..sort();
  }

  void _onBidTap(double price) async {
    final double currentPrice = widget.bid;
    final double minDistance = 0.0005; // 5 pips

    if ((price - currentPrice).abs() < minDistance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Precio demasiado cerca del mercado")),
      );
      return;
    }

    final String orderType = price < currentPrice ? 'BUY LIMIT' : 'BUY STOP';
    final String instrument = 'EURUSD';

    final success = await _placePendingOrder(instrument, orderType, 0.01, price);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? '✅ $orderType a $price' : '❌ Error al enviar orden')),
    );
  }

  void _onAskTap(double price) async {
    final double currentPrice = widget.bid;
    final double minDistance = 0.0005; // 5 pips

    if ((price - currentPrice).abs() < minDistance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Precio demasiado cerca del mercado")),
      );
      return;
    }

    final String orderType = price > currentPrice ? 'SELL LIMIT' : 'SELL STOP';
    final String instrument = 'EURUSD';

    final success = await _placePendingOrder(instrument, orderType, 0.01, price);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? '✅ $orderType a $price' : '❌ Error al enviar orden')),
    );
  }

  Future<bool> _placePendingOrder(String instrument, String orderType, double volume, double price) async {
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/pending_order'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'instrument': instrument,
          'order_type': orderType,
          'volume': volume,
          'price': price,
          'sl_pips': 10,
          'tp_pips': 30,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error en _placePendingOrder: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!, width: 0.5),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Expanded(
                  flex: 2,
                  child: Text('Bids', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  flex: 1,
                  child: Text('Last', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Asks', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: 20,
              itemBuilder: (context, index) {
                final price = priceLevels[index];
                final bool isBidBelow = price < widget.bid;
                final bool isAskAbove = price > widget.bid;
                final bool isCloseToBid = (price - widget.bid).abs() < 0.00005;

                return Column(
                  children: [
                    const Divider(height: 1, color: Colors.grey),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () => _onBidTap(price),
                            child: Container(
                              color: isCloseToBid
                                  ? Colors.yellow.withOpacity(0.3)
                                  : isBidBelow
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                              child: Row(
                                children: [
                                  Text(
                                    price.toStringAsFixed(5),
                                    style: TextStyle(
                                      color: isBidBelow ? Colors.green : Colors.orange,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isBidBelow ? Colors.green : Colors.orange,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text('100', style: TextStyle(color: Colors.white, fontSize: 10)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Container(
                            alignment: Alignment.center,
                            child: Text(
                              isCloseToBid ? widget.bid.toStringAsFixed(5) : '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            onTap: () => _onAskTap(price),
                            child: Container(
                              color: isCloseToBid
                                  ? Colors.yellow.withOpacity(0.3)
                                  : isAskAbove
                                      ? Colors.red.withOpacity(0.1)
                                      : Colors.blue.withOpacity(0.1),
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isAskAbove ? Colors.red : Colors.blue,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text('100', style: TextStyle(color: Colors.white, fontSize: 10)),
                                  ),
                                  const Spacer(),
                                  Text(
                                    price.toStringAsFixed(5),
                                    style: TextStyle(
                                      color: isAskAbove ? Colors.red : Colors.blue,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}