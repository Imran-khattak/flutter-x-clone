enum AuthState { initial, loading, authenticated, unauthenticated, error }

enum NotificationType {
  follow,
  like,
  comment;

  static NotificationType fromString(String type) {
    switch (type.toLowerCase()) {
      case 'follow':
        return NotificationType.follow;
      case 'like':
        return NotificationType.like;
      case 'comment':
        return NotificationType.comment;
      default:
        return NotificationType.follow;
    }
  }

  String toJson() {
    return toString().split('.').last;
  }
}
