// lib/services/trading_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class TradingService {
  static const String _baseUrl = 'http://127.0.0.1:8000';

  // --- Manual Trade ---
  Future<bool> manualTrade(String instrument, String side, double volume) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/manual_trade'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'instrument': instrument,
          'side': side,
          'volume': volume,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error en manualTrade: $e');
      return false;
    }
  }

  // --- Flatten ---
  Future<bool> flatten(String instrument) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/flatten'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'instrument': instrument}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error en flatten: $e');
      return false;
    }
  }

  // --- Breakeven ---
  Future<bool> breakeven(String instrument, {int extraPips = 1}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/breakeven'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'instrument': instrument,
          'extra_pips': extraPips,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error en breakeven: $e');
      return false;
    }
  }

  // --- Trail Stop ---
  Future<bool> trailStop(String instrument, {int pipsToAdd = 1}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/trail_stop'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'instrument': instrument,
          'pips_to_add': pipsToAdd,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error en trailStop: $e');
      return false;
    }
  }

  // --- Pending Order ---
  Future<bool> placePendingOrder(String instrument, String orderType, double volume, double price) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/pending_order'),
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
      print('Error en placePendingOrder: $e');
      return false;
    }
  }
}
