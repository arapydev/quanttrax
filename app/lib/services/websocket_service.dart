// lib/services/websocket_service.dart
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  static const String _url = 'ws://localhost:8000/ws/market_data';
  late WebSocketChannel _channel;

  // Stream para emitir datos recibidos
  Stream<Map<String, dynamic>> get stream {
    return _channel.stream.map((message) {
      try {
        return json.decode(message) as Map<String, dynamic>;
      } on FormatException {
        return {};
      }
    });
  }

  // Conectar al WebSocket
  void connect() {
    _channel = WebSocketChannel.connect(Uri.parse(_url));
    print('✅ Conectado al WebSocket: $_url');
  }

  // Desconectar
  void disconnect() {
    _channel.sink.close();
    print('🔌 WebSocket desconectado');
  }

  // Enviar un mensaje (por si necesitás enviar comandos)
  void send(dynamic data) {
    _channel.sink.add(json.encode(data));
  }
}