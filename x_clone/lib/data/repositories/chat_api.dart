import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:x_clone/data/repositories/base_api.dart';
import 'package:x_clone/features/models/chat_model.dart';
import 'package:x_clone/features/models/chat_room_model.dart';

class ChatApi {
  // Get all chat rooms
  Future<List<ChatRoomModel>> getChatRooms() async {
    try {
      final headers = await BaseApi.authHeaders;
      final response = await http.get(
        Uri.parse('${BaseApi.baseUrl}/chat/rooms'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((room) => ChatRoomModel.fromJson(room)).toList();
      } else {
        throw Exception('Failed to load chat rooms');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Get or create chat room with user
  Future<ChatRoomModel> getOrCreateChatRoom(String userId) async {
    try {
      final headers = await BaseApi.authHeaders;
      final response = await http.post(
        Uri.parse('${BaseApi.baseUrl}/chat/room/$userId'),
        headers: headers,
      );

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print("Parsed JSON: $jsonData");

        return ChatRoomModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to create chat room: ${response.statusCode}');
      }
    } catch (e) {
      print("❌ API Error: $e");
      rethrow;
    }
  }

  // Get messages for a room
  Future<Map<String, dynamic>> getMessages(
    String roomId, {
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final headers = await BaseApi.authHeaders;
      final response = await http.get(
        Uri.parse(
          '${BaseApi.baseUrl}/chat/messages/$roomId?page=$page&limit=$limit',
        ),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'messages': (data['messages'] as List)
              .map((msg) => MessageModel.fromJson(msg))
              .toList(),
          'totalPages': data['totalPages'],
          'currentPage': data['currentPage'],
        };
      } else {
        throw Exception('Failed to load messages');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Send a message
  Future<MessageModel> sendMessage({
    required String roomId,
    required String message,
    String messageType = 'text',
    String? mediaUrl,
  }) async {
    try {
      final headers = await BaseApi.authHeaders;
      final response = await http.post(
        Uri.parse('${BaseApi.baseUrl}/chat/send'),
        headers: headers,
        body: json.encode({
          'roomId': roomId,
          'message': message,
          'messageType': messageType,
          'mediaUrl': mediaUrl,
        }),
      );

      if (response.statusCode == 201) {
        return MessageModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Mark messages as read
  Future<void> markAsRead(String roomId) async {
    try {
      final headers = await BaseApi.authHeaders;
      await http.put(
        Uri.parse('${BaseApi.baseUrl}/chat/read/$roomId'),
        headers: headers,
      );
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Delete a message
  Future<void> deleteMessage(String messageId) async {
    try {
      final headers = await BaseApi.authHeaders;
      await http.delete(
        Uri.parse('${BaseApi.baseUrl}/chat/message/$messageId'),
        headers: headers,
      );
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
