// lib/models/message_model.dart
import 'package:x_clone/features/models/user_model.dart';

class MessageModel {
  final String id;
  final String roomId;
  final UserModel sender;
  final String message;
  final String messageType;
  final String? mediaUrl;
  final List<String> readBy;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  MessageModel({
    required this.id,
    required this.roomId,
    required this.sender,
    required this.message,
    required this.messageType,
    this.mediaUrl,
    required this.readBy,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? '',
      roomId: json['roomId'] ?? '',
      sender: UserModel.fromJson(json['sender']),
      message: json['message'] ?? '',
      messageType: json['messageType'] ?? 'text',
      mediaUrl: json['mediaUrl'],
      readBy: List<String>.from(json['readBy'] ?? []),
      isDeleted: json['isDeleted'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  bool isRead(String userId) {
    return readBy.contains(userId);
  }
}
