// lib/providers/chat_provider.dart
import 'package:flutter/material.dart';
import 'package:x_clone/data/repositories/chat_api.dart';
import 'package:x_clone/data/services/socket_io_services.dart';
import 'package:x_clone/features/models/chat_model.dart';
import 'package:x_clone/features/models/chat_room_model.dart';

class ChatProvider with ChangeNotifier {
  final ChatApi _apiService = ChatApi();
  final SocketService _socketService = SocketService();

  List<ChatRoomModel> _chatRooms = [];
  bool _isLoading = false;
  String? _error;

  List<ChatRoomModel> get chatRooms => _chatRooms;
  bool get isLoading => _isLoading;
  String? get error => _error;
  SocketService get socketService => _socketService;

  // Initialize socket connection
  void initSocket(String userId) {
    _socketService.connect(userId);
    _setupSocketListeners();
  }

  void _setupSocketListeners() {
    print('═══════════════════════════════════════════');
    print('🎧 SETTING UP CHAT PROVIDER SOCKET LISTENERS');
    print('═══════════════════════════════════════════');

    // Listen for new messages
    _socketService.onNewMessage((data) {
      try {
        print('═══════════════════════════════════════════');
        print('📨 NEW MESSAGE IN CHAT PROVIDER');
        print('═══════════════════════════════════════════');
        print('Raw data: $data');
        print('Data type: ${data.runtimeType}');

        // Extract the actual data object
        // Sometimes socket.io sends [data, eventName] format
        dynamic actualData = data;
        if (data is List && data.isNotEmpty) {
          actualData = data[0];
          print('⚠️ Data was a list, extracted first element');
          print('Extracted data: $actualData');
        }

        // Safely get roomId as String
        final roomId = actualData['roomId']?.toString() ?? '';

        print('Converted roomId: $roomId');
        print('Current chat rooms count: ${_chatRooms.length}');

        // Debug: Print all room IDs
        for (var i = 0; i < _chatRooms.length; i++) {
          print(
            '  Room $i ID: ${_chatRooms[i].roomId} (type: ${_chatRooms[i].roomId.runtimeType})',
          );
        }

        // Find the room - convert both to String for comparison
        final index = _chatRooms.indexWhere(
          (room) => room.roomId.toString() == roomId,
        );

        print('Found index: $index');

        if (index != -1) {
          print('✅ Room found at index $index');

          // Parse message
          final messageData = actualData['message'];
          print('Message data: $messageData');
          print('Message data type: ${messageData.runtimeType}');

          final message = MessageModel.fromJson(messageData);
          print('✅ Message parsed: ${message.id}');

          // Update room with new last message
          _chatRooms[index] = _chatRooms[index].copyWith(
            lastMessage: message.message,
            lastMessageTime: message.createdAt,
          );

          print('✅ Room updated with last message');

          // Move to top
          final room = _chatRooms.removeAt(index);
          _chatRooms.insert(0, room);

          print('✅ Room moved to top');

          notifyListeners();
          print('✅ notifyListeners() called');
        } else {
          print('⚠️ Room not found in chat rooms list');
        }

        print('═══════════════════════════════════════════');
      } catch (e, stackTrace) {
        print('❌ ERROR in onNewMessage handler:');
        print('Error: $e');
        print('Stack trace: $stackTrace');
        print('═══════════════════════════════════════════');
      }
    });

    // Listen for unread count updates
    _socketService.onUnreadUpdate((data) {
      try {
        print('═══════════════════════════════════════════');
        print('📊 UNREAD COUNT UPDATE');
        print('═══════════════════════════════════════════');
        print('Raw data: $data');
        print('Data type: ${data.runtimeType}');

        // Extract the actual data object
        dynamic actualData = data;
        if (data is List && data.isNotEmpty) {
          actualData = data[0];
          print('⚠️ Data was a list, extracted first element');
        }

        // Safely get roomId as String
        final roomId = actualData['roomId']?.toString() ?? '';
        final unreadCount = actualData['unreadCount'] as int? ?? 0;

        print('Room ID: $roomId');
        print('Unread count: $unreadCount');

        // Find the room - convert both to String for comparison
        final index = _chatRooms.indexWhere(
          (room) => room.roomId.toString() == roomId,
        );

        if (index != -1) {
          print('✅ Updating unread count for room at index $index');

          _chatRooms[index] = _chatRooms[index].copyWith(
            unreadCount: unreadCount,
          );

          notifyListeners();
          print('✅ Unread count updated');
        } else {
          print('⚠️ Room not found for unread update');
        }
        print('═══════════════════════════════════════════');
      } catch (e, stackTrace) {
        print('❌ ERROR in onUnreadUpdate handler:');
        print('Error: $e');
        print('Stack trace: $stackTrace');
      }
    });

    print('✅ Chat provider socket listeners setup complete');
    print('═══════════════════════════════════════════');
  }

  // Fetch all chat rooms
  Future<void> fetchChatRooms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📥 Fetching chat rooms...');
      _chatRooms = await _apiService.getChatRooms();
      print('✅ Fetched ${_chatRooms.length} chat rooms');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Error fetching chat rooms: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get or create chat room
  Future<ChatRoomModel?> getOrCreateChatRoom(String userId) async {
    try {
      print('═══════════════════════════════════════════');
      print('🆕 GET OR CREATE CHAT ROOM');
      print('═══════════════════════════════════════════');
      print('Target user ID: $userId');

      final room = await _apiService.getOrCreateChatRoom(userId);

      print('✅ Room retrieved: ${room.roomId}');
      print('Room ID type: ${room.roomId.runtimeType}');

      // Check if room already exists
      final existingIndex = _chatRooms.indexWhere(
        (r) => r.roomId.toString() == room.roomId.toString(),
      );

      if (existingIndex == -1) {
        print('➕ Adding new room to list');
        _chatRooms.insert(0, room);
      } else {
        print('✅ Room already exists at index $existingIndex');
      }

      notifyListeners();
      print('═══════════════════════════════════════════');

      return room;
    } catch (e) {
      print('═══════════════════════════════════════════');
      print('❌ ERROR in getOrCreateChatRoom');
      print('═══════════════════════════════════════════');
      print('Error: $e');
      print('Stack trace: ${StackTrace.current}');
      print('═══════════════════════════════════════════');

      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Mark room as read
  Future<void> markRoomAsRead(String roomId) async {
    try {
      print('✅ Marking room as read: $roomId');

      await _apiService.markAsRead(roomId);

      final index = _chatRooms.indexWhere(
        (room) => room.roomId.toString() == roomId.toString(),
      );

      if (index != -1) {
        _chatRooms[index] = _chatRooms[index].copyWith(unreadCount: 0);
        notifyListeners();
        print('✅ Room marked as read locally');
      }
    } catch (e) {
      print('❌ Error marking as read: $e');
    }
  }

  // Disconnect socket (call on logout)
  void disconnectSocket() {
    print('🔌 Disconnecting socket from ChatProvider');
    _socketService.disconnect();
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}
