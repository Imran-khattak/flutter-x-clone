class UserModel {
  final String id;
  final String username;
  final String name;
  final String email;
  final String password;
  final String profilePic;
  final String bannerPic;
  final String profileBio;
  final String location;
  final String website;
  final DateTime dateOfBirth;
  final DateTime createdAt;

  // Lists for checking relationships
  final List<String> followingList;
  final List<String> followersList;

  // Counts for display (more efficient)
  final int following;
  final int followers;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.password,
    required this.bannerPic,
    required this.profilePic,
    required this.profileBio,
    required this.location,
    required this.website,
    required this.dateOfBirth,
    required this.createdAt,
    this.followingList = const [],
    this.followersList = const [],
    required this.following,
    required this.followers,
  });

  // Helper method to check if current user follows a specific user
  bool isFollowing(String userId) {
    return followingList.contains(userId);
  }

  // Helper method to check if a specific user follows current user
  bool isFollowedBy(String userId) {
    return followersList.contains(userId);
  }

  static UserModel empty() => UserModel(
    id: '',
    username: '',
    name: '',
    email: '',
    password: '',
    profilePic: '',
    profileBio: '',
    website: '',
    location: '',
    bannerPic: '',
    dateOfBirth: DateTime.now(),
    createdAt: DateTime.now(),
    followingList: const [],
    followersList: const [],
    following: 0,
    followers: 0,
  );

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      '_id': id,
      'name': name,
      'email': email,
      'password': password,
      'profilePic': profilePic,
      'profileBio': profileBio,
      'bannerPic': bannerPic,
      'location': location,
      'website': website,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'following': following,
      'followers': followers,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Parse following field
    List<String> followingList = [];
    int followingCount = 0;

    if (json['following'] is List) {
      followingList = (json['following'] as List)
          .map((e) => e.toString())
          .toList();
      followingCount = followingList.length;
    } else if (json['following'] is int || json['following'] is num) {
      followingCount = (json['following'] as num).toInt();
    }

    // Parse followers field
    List<String> followersList = [];
    int followersCount = 0;

    if (json['followers'] is List) {
      followersList = (json['followers'] as List)
          .map((e) => e.toString())
          .toList();
      followersCount = followersList.length;
    } else if (json['followers'] is int || json['followers'] is num) {
      followersCount = (json['followers'] as num).toInt();
    }

    return UserModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      profilePic: json['profilePic'] ?? '',
      bannerPic: json['bannerPic'] ?? '',
      profileBio: json['profileBio'] ?? '',
      location: json['location'] ?? '',
      website: json['website'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : DateTime.now(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      followingList: followingList,
      followersList: followersList,
      following: followingCount,
      followers: followersCount,
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? username,
    String? profilePic,
    String? profileBio,
    String? bannerPic,
    String? location,
    String? website,
    DateTime? dateOfBirth,
    DateTime? createdAt,
    List<String>? followingList,
    List<String>? followersList,
    int? following,
    int? followers,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      profilePic: profilePic ?? this.profilePic,
      bannerPic: bannerPic ?? this.bannerPic,
      profileBio: profileBio ?? this.profileBio,
      website: website ?? this.website,
      location: location ?? this.location,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      createdAt: createdAt ?? this.createdAt,
      followingList: followingList ?? this.followingList,
      followersList: followersList ?? this.followersList,
      following: following ?? this.following,
      followers: followers ?? this.followers,
    );
  }
}
