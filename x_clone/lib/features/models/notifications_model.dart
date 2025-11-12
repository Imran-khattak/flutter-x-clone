import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/features/models/post_model.dart';
import 'package:x_clone/features/models/comment_model.dart';
import 'package:x_clone/utils/enums/enums.dart';

class NotificationModel {
  final String id;
  final UserModel from; // User who triggered the notification
  final UserModel to; // User receiving the notification
  final NotificationType type;
  final PostModel? post; // Optional - only for like and comment notifications
  final CommentModel? comment; // Optional - only for comment notifications
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationModel({
    required this.id,
    required this.from,
    required this.to,
    required this.type,
    this.post,
    this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper method to get notification message
  String getMessage() {
    switch (type) {
      case NotificationType.follow:
        return '${from.name} started following you';
      case NotificationType.like:
        return '${from.name} liked your post';
      case NotificationType.comment:
        return '${from.name} commented on your post';
    }
  }

  // Helper method to check if notification has post data
  bool get hasPost => post != null;

  // Helper method to check if notification has comment data
  bool get hasComment => comment != null;

  // Empty/default notification
  static NotificationModel empty() => NotificationModel(
    id: '',
    from: UserModel.empty(),
    to: UserModel.empty(),
    type: NotificationType.follow,
    post: null,
    comment: null,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  // From JSON
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? '',
      from: json['from'] is Map<String, dynamic>
          ? UserModel.fromJson(json['from'])
          : UserModel.empty(),
      to: json['to'] is Map<String, dynamic>
          ? UserModel.fromJson(json['to'])
          : UserModel.empty(),
      type: NotificationType.fromString(json['type'] ?? 'follow'),
      post: json['post'] != null && json['post'] is Map<String, dynamic>
          ? PostModel.fromJson(json['post'])
          : null,
      comment:
          json['comment'] != null && json['comment'] is Map<String, dynamic>
          ? CommentModel.fromJson(json['comment'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt']).toLocal()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt']).toLocal()
          : DateTime.now(),
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'from': from.toJson(),
      'to': to.toJson(),
      'type': type.toJson(),
      'post': post?.toJson(),
      'comment': comment?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // CopyWith method for immutability
  NotificationModel copyWith({
    String? id,
    UserModel? from,
    UserModel? to,
    NotificationType? type,
    PostModel? post,
    CommentModel? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      type: type ?? this.type,
      post: post ?? this.post,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
