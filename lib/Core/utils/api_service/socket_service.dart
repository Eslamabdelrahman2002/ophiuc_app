import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/material.dart';

class SocketService {
  late IO.Socket socket;

  final ValueNotifier<Map<String, dynamic>?> sensorDataNotifier = ValueNotifier(null);

  SocketService() {
    _initSocket();
  }

  void _initSocket() {
    socket = IO.io(
      'http://192.168.1.30:4000', // ← غيّريه لو بتجربي على موبايل حقيقي
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket.onConnect((_) {
      print('✅ Connected to server');

      // ✨ Emit a test event to the server
      socket.emit('test', {'message': 'Hello from Flutter 💬'});
    });

    socket.onDisconnect((_) {
      print('❌ Disconnected from server');
    });

    socket.onConnectError((error) {
      print('❌ Socket Connection Error: $error');
    });

    socket.onError((error) {
      print('❌ Socket Error: $error');
    });

    socket.on('sensor_data', (data) {
      print('📩 Sensor data from server: $data');
      if (data is Map<String, dynamic>) {
        sensorDataNotifier.value = data;
      } else {
        print('Received non-map data from socket: $data');
      }
    });

    socket.on('message', (data) {
      print('📩 Generic message from server: $data');
    });

    // لو السيرفر بيبعت reply على test:
    socket.on('reply', (data) {
      print('📨 Reply from server: $data');
    });
  }

  void connect() {
    if (!socket.connected) {
      socket.connect();
    }
  }

  void disconnect() {
    if (socket.connected) {
      socket.disconnect();
    }
  }

  void sendData(Map<String, dynamic> data) {
    if (socket.connected) {
      socket.emit('flutter_data', data);
    } else {
      print('Socket not connected, cannot send data.');
    }
  }

  void dispose() {
    sensorDataNotifier.dispose();
    socket.dispose();
    }
}
