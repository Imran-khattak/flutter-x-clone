// lib/providers/message_provider.dart
import 'package:flutter/material.dart';
import 'package:x_clone/data/repositories/chat_api.dart';
import 'package:x_clone/data/services/socket_io_services.dart';
import 'package:x_clone/features/models/chat_model.dart';

class MessageProvider with ChangeNotifier {
  final ChatApi _apiService = ChatApi();
  final SocketService _socketService;

  List<MessageModel> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  String? _typingUserId;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;
  bool get hasMore => _currentPage < _totalPages;
  String? get typingUserId => _typingUserId;

  MessageProvider(this._socketService);

  void setupSocketListeners(String roomId, String currentUserId) {
    print('═══════════════════════════════════════════');
    print('🎧 SETTING UP SOCKET LISTENERS');
    print('═══════════════════════════════════════════');
    print('Room ID: $roomId');
    print('Current User ID: $currentUserId');
    print('═══════════════════════════════════════════');

    // Listen for new messages
    _socketService.onNewMessage((data) {
      try {
        print('═══════════════════════════════════════════');
        print('📨 NEW MESSAGE RECEIVED VIA SOCKET');
        print('═══════════════════════════════════════════');
        print('Raw data: $data');
        print('Data type: ${data.runtimeType}');

        // Extract the actual data object
        dynamic actualData = data;
        if (data is List && data.isNotEmpty) {
          actualData = data[0];
          print('⚠️ Data was a list, extracted first element');
        }

        final dataRoomId = actualData['roomId']?.toString() ?? '';
        print('Room ID from data: $dataRoomId');
        print('Expected Room ID: $roomId');
        print('Match: ${dataRoomId.toString() == roomId.toString()}');
        print('═══════════════════════════════════════════');

        if (dataRoomId.toString() == roomId.toString()) {
          final message = MessageModel.fromJson(actualData['message']);
          print('✅ Message parsed: ${message.id}');
          print('   Sender: ${message.sender.username}');
          print('   Message: ${message.message}');
          print('   Current messages count: ${_messages.length}');

          // Check if message already exists
          final exists = _messages.any(
            (m) => m.id.toString() == message.id.toString(),
          );
          print('   Message already exists: $exists');

          if (!exists) {
            _messages.add(message);
            print('   ✅ Message added to list');
            print('   New messages count: ${_messages.length}');
            notifyListeners();
            print('   ✅ notifyListeners() called');
          } else {
            print('   ⚠️ Duplicate message, not adding');
          }
        } else {
          print('⚠️ Message for different room, ignoring');
        }
      } catch (e, stackTrace) {
        print('❌ Error in onNewMessage handler:');
        print('Error: $e');
        print('Stack trace: $stackTrace');
      }
    });

    // Listen for deleted messages
    _socketService.onMessageDeleted((data) {
      print('🗑️ MESSAGE DELETED VIA SOCKET');
      print('Data: $data');

      if (data['roomId'] == roomId) {
        final messageId = data['messageId'];
        final removedCount = _messages.length;
        _messages.removeWhere((m) => m.id == messageId);
        print('✅ Removed ${removedCount - _messages.length} message(s)');
        notifyListeners();
      }
    });

    // Listen for read receipts
    _socketService.onMessagesRead((data) {
      try {
        print('═══════════════════════════════════════════');
        print('✅ MESSAGES READ VIA SOCKET');
        print('═══════════════════════════════════════════');
        print('Raw data: $data');
        print('Data type: ${data.runtimeType}');

        // Extract the actual data object
        // Sometimes socket.io sends [data, eventName] format
        dynamic actualData = data;
        if (data is List && data.isNotEmpty) {
          actualData = data[0];
          print('⚠️ Data was a list, extracted first element');
        }

        print('Actual data: $actualData');
        print('Actual data type: ${actualData.runtimeType}');

        // Safely get roomId and userId as Strings
        final dataRoomId = actualData['roomId']?.toString() ?? '';
        final userId = actualData['userId']?.toString() ?? '';

        print('Room ID from data: $dataRoomId');
        print('Expected Room ID: $roomId');
        print('User ID: $userId');
        print('Match: ${dataRoomId.toString() == roomId.toString()}');
        print('═══════════════════════════════════════════');

        if (dataRoomId.toString() == roomId.toString()) {
          int updatedCount = 0;
          print('Messages count: ${_messages.length}');

          for (var i = 0; i < _messages.length; i++) {
            final message = _messages[i];
            print('Message $i: id=${message.id}, readBy=${message.readBy}');

            // Check if userId is not already in readBy list
            final alreadyRead = message.readBy.any(
              (id) => id.toString() == userId.toString(),
            );

            if (!alreadyRead) {
              message.readBy.add(userId);
              updatedCount++;
              print('  ✅ Added $userId to readBy');
            } else {
              print('  ⚠️ User already in readBy list');
            }
          }

          print('✅ Updated $updatedCount message(s) read status');
          notifyListeners();
        } else {
          print('⚠️ Message read event for different room, ignoring');
        }
      } catch (e, stackTrace) {
        print('❌ ERROR in onMessagesRead handler:');
        print('Error: $e');
        print('Stack trace: $stackTrace');
      }
    });

    // Listen for typing indicator
    _socketService.onUserTyping((data) {
      final userId = data['userId'];
      final isTyping = data['isTyping'];

      print(
        '⌨️ TYPING INDICATOR: User $userId is ${isTyping ? "typing" : "stopped"}',
      );

      if (userId != currentUserId) {
        _typingUserId = isTyping ? userId : null;
        notifyListeners();
      }
    });

    print('✅ All socket listeners setup complete');
  }

  // Fetch messages
  Future<void> fetchMessages(String roomId, {bool loadMore = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    if (!loadMore) {
      _messages.clear();
      _currentPage = 1;
    }
    _error = null;
    notifyListeners();

    try {
      print(
        '📥 Fetching messages for room: $roomId (page: ${loadMore ? _currentPage + 1 : 1})',
      );

      final result = await _apiService.getMessages(
        roomId,
        page: loadMore ? _currentPage + 1 : 1,
      );

      final newMessages = result['messages'] as List<MessageModel>;
      print('✅ Fetched ${newMessages.length} messages');

      if (loadMore) {
        _messages.insertAll(0, newMessages);
        _currentPage++;
      } else {
        _messages = newMessages;
      }

      _totalPages = result['totalPages'];
      _isLoading = false;
      notifyListeners();

      print('✅ Total messages now: ${_messages.length}');
    } catch (e) {
      print('❌ Error fetching messages: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Send message
  Future<void> sendMessage({
    required String roomId,
    required String message,
    String messageType = 'text',
    String? mediaUrl,
  }) async {
    if (_isSending) return;

    _isSending = true;
    notifyListeners();

    try {
      print('═══════════════════════════════════════════');
      print('📤 SENDING MESSAGE API CALL');
      print('═══════════════════════════════════════════');
      print('Room ID: $roomId');
      print('Message: $message');
      print('═══════════════════════════════════════════');

      await _apiService.sendMessage(
        roomId: roomId,
        message: message,
        messageType: messageType,
        mediaUrl: mediaUrl,
      );

      print('✅ Message sent successfully via API');
      print('⏳ Waiting for socket event to add message to UI...');

      _isSending = false;
      notifyListeners();
    } catch (e) {
      print('❌ Error sending message: $e');
      _error = e.toString();
      _isSending = false;
      notifyListeners();
    }
  }

  // Delete message
  Future<void> deleteMessage(String messageId) async {
    try {
      print('🗑️ Deleting message: $messageId');
      await _apiService.deleteMessage(messageId);
      print('✅ Delete API call successful');
      // Message will be removed via socket listener
    } catch (e) {
      print('❌ Error deleting message: $e');
      _error = e.toString();
      notifyListeners();
    }
  }

  // Send typing indicator
  void sendTypingIndicator(String roomId, String userId, bool isTyping) {
    _socketService.sendTyping(roomId, userId, isTyping);
  }

  void clearMessages() {
    print('🧹 Clearing messages');
    _messages.clear();
    _currentPage = 1;
    _totalPages = 1;
    _typingUserId = null;
    notifyListeners();
  }
}
