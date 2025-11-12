import 'package:flutter/material.dart';
import 'package:x_clone/data/repositories/comments_api.dart';
import 'package:x_clone/features/models/comment_model.dart';
import 'package:x_clone/utils/snackbars/custom_snackbar.dart';
import 'package:x_clone/utils/snackbars/top_snackbar.dart';

class CommentsController with ChangeNotifier {
  final comment = TextEditingController();
  bool _isLoading = false;
  bool _isLoadingReply = false;
  List<CommentModel> _comments = [];
  String _errorMessage = '';
  String? _deletingCommentId; // Track which comment is being deleted
  bool _isDeleting = false;

  String get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  List<CommentModel> get comments => _comments;
  bool get isLoadingReply => _isLoadingReply;
  bool get isDeleting => _isDeleting;
  String? get deletingCommentId => _deletingCommentId;

  Future<void> getComments(BuildContext context, String postId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final commentApi = CommentsApi();
      final response = await commentApi.getComments(postId);

      if (response.success && response.data != null) {
        final commentData = response.data['comments'];

        if (commentData is List) {
          _comments = commentData
              .map((post) => CommentModel.fromJson(post))
              .toList();

          debugPrint("📱 user side Loaded ${_comments.length} all comments");
          debugPrint("all comments list: ${_comments.length}");
          debugPrint("all comments fetched successfully");

          _isLoading = false;
          notifyListeners();
        } else {
          debugPrint("Error while getting all comments in response");
          _errorMessage = 'Error while getting all comments in response';
          _isLoading = false;
          notifyListeners();
        }
      } else {
        _isLoading = false;
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Getting all comments error: $e");
    }
  }

  Future<void> craeteComments(
    BuildContext context,
    String postId,
    dynamic currentUser, {
    VoidCallback? onCommentAdded, // Add callback parameter
  }) async {
    try {
      _isLoadingReply = true;
      notifyListeners();

      final commentApi = CommentsApi();
      final response = await commentApi.createComments(postId, comment.text);

      debugPrint("comments response: ${response.success}");

      if (response.success) {
        debugPrint("comments added successfully");

        // Add the new comment to the top of the list immediately
        // Assuming response.data contains the newly created comment
        if (response.data != null && response.data['comment'] != null) {
          // Create a complete comment object with user data
          final commentData = Map<String, dynamic>.from(
            response.data['comment'],
          );

          // Also try userId field if your model uses that
          commentData['userId'] = {
            '_id': currentUser.id,
            'id': currentUser.id,
            'username': currentUser.username,
            'name': currentUser.name,
            'profilePic': currentUser.profilePic ?? '',
          };

          final newComment = CommentModel.fromJson(commentData);
          debugPrint("New comment user: ${newComment.user.name}");
          _comments.insert(0, newComment); // Add to the beginning of the list
        }

        clearForm();
        // Trigger the callback to update comment count
        onCommentAdded?.call();

        TopSnackBar.successPostSnackBar(
          context: context,
          title: 'Reply Added! 🎉',
          message: 'Your reply has been added successfully',
          duration: 3,
        );

        _isLoadingReply = false;
        notifyListeners();
      } else {
        debugPrint("failed to add comments");
        _isLoadingReply = false;
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _isLoadingReply = false;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("failed to add comments error: $e");
    }
  }

  /// Delete a comment with optimistic UI update
  Future<void> deleteComment(
    BuildContext context,
    String commentId,
    String postId, {
    VoidCallback? onCommentDeleted,
  }) async {
    try {
      _isDeleting = true;
      _deletingCommentId = commentId;
      notifyListeners();

      // Find the comment index for optimistic update
      final commentIndex = _comments.indexWhere((c) => c.id == commentId);
      if (commentIndex == -1) {
        debugPrint("Comment not found: $commentId");
        _isDeleting = false;
        _deletingCommentId = null;
        notifyListeners();
        return;
      }

      // Store the comment for rollback if needed
      final deletedComment = _comments[commentIndex];

      // Optimistic update - remove from list immediately
      _comments.removeAt(commentIndex);
      notifyListeners();

      debugPrint("Optimistically removed comment: $commentId");

      // Make API call
      final commentApi = CommentsApi();
      final response = await commentApi.deleteComments(commentId);

      if (response.success) {
        debugPrint("Comment deleted successfully: ${response.message}");

        // Trigger callback to decrement comment count
        onCommentDeleted?.call();

        TLoaders.successSnackBar(
          context: context,
          title: "Deleted!",
          message: response.message,
        );

        _isDeleting = false;
        _deletingCommentId = null;
        notifyListeners();
      } else {
        // Revert on failure - add the comment back
        _comments.insert(commentIndex, deletedComment);

        debugPrint("Failed to delete comment: ${response.message}");

        TLoaders.errorSnackBar(
          context: context,
          title: "Failed",
          message: response.message,
        );

        _isDeleting = false;
        _deletingCommentId = null;
        notifyListeners();
      }
    } catch (e) {
      _isDeleting = false;
      _deletingCommentId = null;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Error",
        message: 'Failed to delete comment: $e',
      );

      debugPrint("Delete comment error: $e");
    }
  }

  void clearForm() {
    comment.clear();
    notifyListeners();
  }

  // Add this method to clear comments when leaving the screen
  void clearComments() {
    _comments = [];
    notifyListeners();
  }
}
