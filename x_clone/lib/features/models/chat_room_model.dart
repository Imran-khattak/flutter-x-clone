// lib/models/chat_room_model.dart
import 'package:x_clone/features/models/user_model.dart';

class ChatRoomModel {
  final String roomId;
  final UserModel user;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;
  final DateTime updatedAt;

  ChatRoomModel({
    required this.roomId,
    required this.user,
    this.lastMessage, // Make this nullable in constructor too
    this.lastMessageTime,
    required this.unreadCount,
    required this.updatedAt,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      roomId: json['roomId'] ?? '',
      user: UserModel.fromJson(json['user']),
      lastMessage: json['lastMessage']?.toString().isEmpty ?? true
          ? null
          : json['lastMessage'], // Handle empty string
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.parse(json['lastMessageTime'])
          : null,
      unreadCount: json['unreadCount'] ?? 0,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(), // ✅ Default to now if missing
    );
  }

  ChatRoomModel copyWith({
    String? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
  }) {
    return ChatRoomModel(
      roomId: roomId,
      user: user,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      updatedAt: DateTime.now(),
    );
  }
}
