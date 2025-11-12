import 'package:x_clone/features/models/user_model.dart';

class PostModel {
  final String id;
  final UserModel user; // Using your existing UserModel
  final String content;
  final List<String> images;
  final List<String> likes;
  final List<String> reposts;
  final List<String> comments;
  final int views;
  final DateTime createdAt;
  final DateTime updatedAt;

  PostModel({
    required this.id,
    required this.user,
    required this.content,
    required this.images,
    required this.likes,
    required this.reposts,
    required this.comments,
    required this.views,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper method to check if current user like a specific Post
  bool isLiked(String userId) {
    return likes.contains(userId);
  }

  // Helper method to check if a specific user like current Post
  bool isLikedBy(String userId) {
    return likes.contains(userId);
  }

  // Empty/default post
  static PostModel empty() => PostModel(
    id: '',
    user: UserModel.empty(),
    content: '',
    images: [],
    likes: [],
    reposts: [],
    comments: [],
    views: 0,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  // From JSON
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['_id'] ?? '',
      user: json['userId'] is Map<String, dynamic>
          ? UserModel.fromJson(json['userId'])
          : UserModel.empty(),
      content: json['content'] ?? '',
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e is String ? e : e.toString())
              .toList() ??
          [],
      likes:
          (json['likes'] as List<dynamic>?)
              ?.map((e) {
                if (e is String) return e;
                if (e is Map<String, dynamic>) return e['_id'] as String? ?? '';
                return e.toString();
              })
              .where((e) => e.isNotEmpty)
              .toList() ??
          [],
      reposts:
          (json['reposts'] as List<dynamic>?)
              ?.map((e) {
                if (e is String) return e;
                if (e is Map<String, dynamic>) return e['_id'] as String? ?? '';
                return e.toString();
              })
              .where((e) => e.isNotEmpty)
              .toList() ??
          [],
      comments:
          (json['comments'] as List<dynamic>?)
              ?.map((e) {
                if (e is String) return e;
                if (e is Map<String, dynamic>) return e['_id'] as String? ?? '';
                return e.toString();
              })
              .where((e) => e.isNotEmpty)
              .toList() ??
          [],
      views: (json['views'] as num?)?.toInt() ?? 0,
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
      'content': content,
      'images': images,
      'likes': likes,
      'reposts': reposts,
      'comments': comments,
      'views': views,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // CopyWith method for immutability
  PostModel copyWith({
    String? id,
    UserModel? user,
    String? content,
    List<String>? images,
    List<String>? likes,
    List<String>? reposts,
    List<String>? comments,
    int? views,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      user: user ?? this.user,
      content: content ?? this.content,
      images: images ?? this.images,
      likes: likes ?? this.likes,
      reposts: reposts ?? this.reposts,
      comments: comments ?? this.comments,
      views: views ?? this.views,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
