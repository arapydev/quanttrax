// lib/screens/home_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

// Importar paneles
import '../widgets/panel/account_panel.dart';
import '../widgets/panel/order_panel.dart';
import '../widgets/panel/positions_panel.dart';
import '../widgets/panel/pending_orders_panel.dart';
import '../widgets/panel/history_panel.dart';

// ✅ Importar el nuevo gráfico
import '../widgets/chart/simple_price_chart.dart';

// Servicio de trading
import '../services/trading_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WebSocketChannel _channel = WebSocketChannel.connect(
    Uri.parse('ws://127.0.0.1:8000/api/ws/market_data'),
  );

  Map<String, dynamic> _data = {};
  final TradingService _tradingService = TradingService();

  // --- Para el gráfico ---
  List<double> priceData = [];
  String currentInstrument = 'EURUSD';

  @override
  void initState() {
    super.initState();
    _channel.stream.listen(
      (message) {
        final decoded = json.decode(message);
        if (decoded is Map<String, dynamic>) {
          setState(() {
            _data = decoded;

            // Actualizar gráfico con el precio actual
            final instData = _data[currentInstrument];
            if (instData != null && instData['bid'] != null) {
              final bid = instData['bid'];
              priceData.add(bid);

              // Mantener solo los últimos 100 puntos
              if (priceData.length > 100) {
                priceData.removeAt(0);
              }
            }
          });
        }
      },
      onError: (error) {
        // Usa logging en producción
      },
      cancelOnError: false,
    );
  }

  @override
  void dispose() {
    _channel.sink.close();
    super.dispose();
  }

  // --- Métodos de trading ---
  Future<void> _executeManualTrade(String side) async {
    if (_data.isEmpty) return;
    final String instrument = _data.keys.firstWhere((k) => k != 'account', orElse: () => 'EURUSD');
    final success = await _tradingService.manualTrade(instrument, side, 0.01);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Orden $side enviada' : 'Error al enviar orden')),
      );
    }
  }

  Future<void> _flatten() async {
    if (_data.isEmpty) return;
    final String instrument = _data.keys.firstWhere((k) => k != 'account', orElse: () => 'EURUSD');
    final success = await _tradingService.flatten(instrument);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Posiciones y órdenes pendientes canceladas' : 'Error al hacer Flatten')),
      );
    }
  }

  Future<void> _breakeven() async {
    if (_data.isEmpty) return;
    final String instrument = _data.keys.firstWhere((k) => k != 'account', orElse: () => 'EURUSD');
    final success = await _tradingService.breakeven(instrument, extraPips: 1);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Breakeven +1 activado' : 'Error en BE+1')),
      );
    }
  }

  Future<void> _trailStop() async {
    if (_data.isEmpty) return;
    final String instrument = _data.keys.firstWhere((k) => k != 'account', orElse: () => 'EURUSD');
    final success = await _tradingService.trailStop(instrument, pipsToAdd: 1);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Trailing Stop +1 activado' : 'Error en TS+1')),
      );
    }
  }

  // --- Extracción de datos ---
  Map<String, dynamic>? getAccount() => _data['account'];

  List<Map<String, dynamic>> getPositions() {
    return _data.entries
        .where((e) => e.key != 'account' && e.value['position'] != null)
        .map((e) {
          final pos = e.value['position'];
          return {
            'symbol': e.key,
            'type': pos['type'],
            'volume': pos['volume'],
            'price_open': pos['price_open'],
            'sl': pos['sl'],
            'tp': pos['tp'],
            'profit': pos['profit'],
          };
        }).toList();
  }

  List<Map<String, dynamic>> getPendingOrders() => [];
  List<Map<String, dynamic>> getHistory() => [
        {
          'symbol': 'EURUSD',
          'type': 'BUY',
          'volume': 0.01,
          'open_price': 1.15800,
          'close_price': 1.15900,
          'profit': 10.0,
        }
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎯 Quanttrax'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Row(
        children: [
          // --- Columna Izquierda: 60% ---
          Expanded(
            flex: 6,
            child: Column(
              children: [
                // --- Gráfico: 60% de altura ---
                Expanded(
                  flex: 6,
                  child: SimplePriceChart(prices: priceData), // ✅ Gráfico con d_chart
                ),
                // --- Paneles: 40% de altura ---
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        AccountPanel(account: getAccount()),
                        const SizedBox(height: 8),
                        PositionsPanel(positions: getPositions()),
                        const SizedBox(height: 8),
                        PendingOrdersPanel(pendingOrders: getPendingOrders()),
                        const SizedBox(height: 8),
                        HistoryPanel(history: getHistory()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // --- Columna Derecha: 40% ---
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: _data.isEmpty
                  ? const Center(child: Text('Conectando al backend...'))
                  : OrderPanelWidget(
                      key: ValueKey(_data.hashCode),
                      data: _data,
                      onBuy: () => _executeManualTrade('BUY'),
                      onSell: () => _executeManualTrade('SELL'),
                      onFlatten: _flatten,
                      onBreakeven: _breakeven,
                      onTrailStop: _trailStop,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}