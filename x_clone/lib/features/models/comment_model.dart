import 'package:x_clone/features/models/user_model.dart';

class CommentModel {
  final String id;
  final UserModel user; // Using your existing UserModel
  final String postId; // Reference to the post
  final String content;
  final List<String> likes;
  final DateTime createdAt;
  final DateTime updatedAt;

  CommentModel({
    required this.id,
    required this.user,
    required this.postId,
    required this.content,
    required this.likes,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper method to check if current user liked this comment
  bool isLiked(String userId) {
    return likes.contains(userId);
  }

  // Helper method to check if a specific user liked this comment
  bool isLikedBy(String userId) {
    return likes.contains(userId);
  }

  // Get like count
  int get likeCount => likes.length;

  // Empty/default comment
  static CommentModel empty() => CommentModel(
    id: '',
    user: UserModel.empty(),
    postId: '',
    content: '',
    likes: [],
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  // From JSON
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['_id'] ?? '',
      user: json['userId'] is Map<String, dynamic>
          ? UserModel.fromJson(json['userId'])
          : UserModel.empty(), // Fallback for non-populated userId
      postId: json['post'] is String
          ? json['post']
          : (json['post'] is Map<String, dynamic>
                ? json['post']['_id'] ?? ''
                : ''),
      content: json['content'] ?? '',
      likes:
          (json['likes'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          [],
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
      'userId': user.toJson(),
      'post': postId,
      'content': content,
      'likes': likes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // CopyWith method for immutability
  CommentModel copyWith({
    String? id,
    UserModel? user,
    String? postId,
    String? content,
    List<String>? likes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CommentModel(
      id: id ?? this.id,
      user: user ?? this.user,
      postId: postId ?? this.postId,
      content: content ?? this.content,
      likes: likes ?? this.likes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
