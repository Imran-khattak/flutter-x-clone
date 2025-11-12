// lib/services/socket_service.dart
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:x_clone/data/repositories/base_api.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;

  IO.Socket? get socket => _socket;
  bool get isConnected => _isConnected;

  void connect(String userId) {
    if (_socket != null && _isConnected && _currentUserId == userId) {
      print('⚠️ Socket already connected for user: $userId');
      return;
    }

    if (_socket != null && _currentUserId != null && _currentUserId != userId) {
      print('🔄 Switching user, disconnecting old socket');
      disconnect();
    }

    _currentUserId = userId;

    try {
      print('═══════════════════════════════════════════');
      print('🔌 SOCKET CONNECTION ATTEMPT');
      print('═══════════════════════════════════════════');
      print('👤 User ID: $userId');

      // ✅ USE serverUrl (without /api) for Socket.IO
      print('🌐 Socket URL: ${BaseApi.serverUrl}');
      print('⏰ Timestamp: ${DateTime.now()}');
      print('═══════════════════════════════════════════');

      _socket = IO.io(
        BaseApi.serverUrl, // ✅ Changed from baseUrl to serverUrl
        IO.OptionBuilder()
            .setTransports(['websocket', 'polling'])
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(5)
            .setReconnectionDelay(1000)
            .setTimeout(10000)
            .build(),
      );

      _socket!.onConnect((_) {
        _isConnected = true;
        print('═══════════════════════════════════════════');
        print('✅ SOCKET CONNECTED SUCCESSFULLY');
        print('═══════════════════════════════════════════');
        print('🆔 Socket ID: ${_socket!.id}');
        print('👤 User ID: $_currentUserId');
        print('⏰ Timestamp: ${DateTime.now()}');
        print('═══════════════════════════════════════════');

        print('👤 Emitting join event for user: $userId');
        _socket!.emit('join', userId);
      });

      _socket!.on('connected', (data) {
        print('═══════════════════════════════════════════');
        print('✅ SERVER CONFIRMED CONNECTION');
        print('═══════════════════════════════════════════');
        print('Data: $data');
        print('═══════════════════════════════════════════');
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        print('❌ Socket disconnected');
      });

      _socket!.onConnectError((error) {
        _isConnected = false;
        print('═══════════════════════════════════════════');
        print('⚠️ CONNECTION ERROR');
        print('═══════════════════════════════════════════');
        print('Error: $error');
        print('URL attempted: ${BaseApi.serverUrl}');
        print('═══════════════════════════════════════════');
      });

      _socket!.onError((error) {
        print('⚠️ Socket error: $error');
      });

      _socket!.on('reconnect_attempt', (attempt) {
        print('🔄 Reconnection attempt: $attempt');
      });

      _socket!.on('reconnect', (attempt) {
        _isConnected = true;
        print('✅ Reconnected after $attempt attempts');
        _socket!.emit('join', userId);
      });
    } catch (e) {
      _isConnected = false;
      print('═══════════════════════════════════════════');
      print('❌ SOCKET CONNECTION FAILED');
      print('═══════════════════════════════════════════');
      print('Error: $e');
      print('User ID: $userId');
      print('⏰ Timestamp: ${DateTime.now()}');
      print('═══════════════════════════════════════════');
    }
  }

  void joinRoom(String roomId) {
    if (_socket != null && _isConnected) {
      print('💬 Joining room: $roomId');
      _socket!.emit('joinRoom', roomId);
    } else {
      print('⚠️ Cannot join room: Socket not connected');
    }
  }

  void leaveRoom(String roomId) {
    if (_socket != null && _isConnected) {
      print('🚪 Leaving room: $roomId');
      _socket!.emit('leaveRoom', roomId);
    }
  }

  void sendTyping(String roomId, String userId, bool isTyping) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing', {
        'roomId': roomId,
        'userId': userId,
        'isTyping': isTyping,
      });
    }
  }

  void onNewMessage(Function(dynamic) callback) {
    _socket?.on('newMessage', callback);
  }

  void onMessageDeleted(Function(dynamic) callback) {
    _socket?.on('messageDeleted', callback);
  }

  void onMessagesRead(Function(dynamic) callback) {
    _socket?.on('messagesRead', callback);
  }

  void onUnreadUpdate(Function(dynamic) callback) {
    _socket?.on('unreadUpdate', callback);
  }

  void onUserTyping(Function(dynamic) callback) {
    _socket?.on('userTyping', callback);
  }

  void disconnect() {
    if (_socket != null) {
      print('🔌 Disconnecting socket');
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      _currentUserId = null;
    }
  }
}
