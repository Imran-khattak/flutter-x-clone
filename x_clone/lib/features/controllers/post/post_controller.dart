import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'package:x_clone/data/repositories/post_api.dart';
import 'package:x_clone/features/models/post_model.dart';
import 'package:x_clone/utils/snackbars/custom_snackbar.dart';
import 'package:x_clone/utils/snackbars/top_snackbar.dart';

class PostController with ChangeNotifier {
  final List<File> _images = [];
  List<PostModel> _tweets = [];
  bool hasLoadedOnce = false; // Add this flag

  // Text controllers
  final contentController = TextEditingController();

  // Track posts currently being liked (to prevent double-tap issues)
  final Set<String> _likingPosts = {};
  bool _hasLoadedPosts = false;
  bool get hasLoadedPosts => _hasLoadedPosts;

  List<File> get images => _images;
  String _errorMessage = '';
  // Loading state
  String get errorMessage => _errorMessage;

  bool _isLoading = false;

  bool get isLoading => _isLoading;
  List<PostModel> get tweets => _tweets;
  // Modified getAllPost method
  Future<void> getAllPost(
    BuildContext context, {
    bool forceRefresh = false,
  }) async {
    // Skip if already loaded and not forcing refresh
    if (_hasLoadedPosts && !forceRefresh) {
      debugPrint("Posts already loaded, skipping fetch");
      return;
    }

    try {
      _isLoading = true;
      notifyListeners();
      final _postApi = PostApi();
      final response = await _postApi.getAllPosts();
      debugPrint("all tweets response : ${response.success}");
      debugPrint("all tweets response data : ${response.data}");

      if (response.success && response.data != null) {
        final postData = response.data['posts'];

        if (postData is List) {
          _tweets = postData.map((post) => PostModel.fromJson(post)).toList();

          debugPrint("📱 user side Loaded ${_tweets.length} all tweets");
          debugPrint("all tweets list: ${_tweets.length}");

          debugPrint("all tweets fetched successfully");
          _isLoading = false;
          _errorMessage = '';
          _hasLoadedPosts = true; // Set flag to true after successful load
          hasLoadedOnce = true; // Set to true after first load attempt
          notifyListeners();
        } else {
          debugPrint("Error while getting all tweets in response");
          _isLoading = false;
          _errorMessage = 'Error while getting all tweets in response';
          notifyListeners();
        }
      } else {
        _isLoading = false;
        debugPrint("all post error: ${response.message}");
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

      debugPrint("Getting all post error: $e");
    }
  }

  // Add a method to refresh posts manually
  Future<void> refreshPosts(BuildContext context) async {
    await getAllPost(context, forceRefresh: true);
  }

  // create post method..
  Future<void> createPost(BuildContext context) async {
    try {
      _isLoading = true;
      notifyListeners();

      final amdinService = PostApi();
      await amdinService.createPost(
        context: context,
        content: contentController.text,

        images: _images,
      );
      // Clear form
      clearForm();
      _isLoading = false;
      notifyListeners();

      // Go back to home screen
      Get.back();

      // Refresh posts to show the newly created post
      await refreshPosts(context);
      TopSnackBar.successPostSnackBar(
        context: context,
        title: 'Post Created! 🎉',
        message: 'Your post has been published successfully',
        duration: 3,
      );
    } catch (e) {
      debugPrint(
        " Error while uploading products controller : ${e.toString()}",
      );
      TLoaders.errorSnackBar(
        context: context,
        title: "❌ Oops!",
        message: 'Error adding product: $e',
      );
    }
  }

  Future<List<File>> filePicker() async {
    List<File> images = [];

    try {
      final files = await FilePicker.platform.pickFiles(
        //  type: FileType.image,
        allowMultiple: true,
      );

      if (files != null && files.files.isNotEmpty) {
        for (int i = 0; i < files.files.length; i++) {
          images.add(File(files.files[i].path!));
        }
      }
    } catch (e) {
      debugPrint(" error while picking files : ${e.toString()}");
    }
    return images;
  }

  Future<void> pickImages(BuildContext context) async {
    try {
      debugPrint("Pick image Called");
      _isLoading = true;
      notifyListeners();
      final result = await filePicker();

      _images.assignAll(result);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint(" Error while picking image : ${e.toString()}");
      TLoaders.errorSnackBar(
        context: context,
        title: "❌ Oops!",
        message: 'Error updating photo: $e',
      );
    }
  }

  /// Toggle like/unlike for a post with optimistic UI update
  Future<void> toggleLike(
    BuildContext context,
    String postId,
    String userId,
  ) async {
    // Prevent multiple simultaneous requests for the same post
    if (_likingPosts.contains(postId)) {
      debugPrint("Already processing like for post: $postId");
      return;
    }

    try {
      _likingPosts.add(postId);

      // Find the post index
      final postIndex = _tweets.indexWhere((post) => post.id == postId);
      if (postIndex == -1) {
        debugPrint("Post not found: $postId");
        return;
      }

      final post = _tweets[postIndex];
      final wasLiked = post.isLiked(userId);

      // Optimistic update - update UI immediately
      List<String> updatedLikes = List<String>.from(post.likes);
      if (wasLiked) {
        updatedLikes.remove(userId);
      } else {
        updatedLikes.add(userId);
      }

      // Update the post in the list
      _tweets[postIndex] = post.copyWith(likes: updatedLikes);
      notifyListeners();

      debugPrint(
        "Optimistic update: Post $postId ${wasLiked ? 'unliked' : 'liked'}",
      );

      // Make API call
      final postApi = PostApi();
      final response = await postApi.likeandUnlikepost(postId);

      if (!response.success) {
        // Revert on failure
        _tweets[postIndex] = post;
        notifyListeners();

        TLoaders.errorSnackBar(
          context: context,
          title: "Failed",
          message: response.message,
        );
        debugPrint("Like API failed: ${response.message}");
      } else {
        debugPrint("Like API success: ${response.message}");
      }
    } catch (e) {
      // Revert on error
      final postIndex = _tweets.indexWhere((post) => post.id == postId);
      if (postIndex != -1) {
        // Find original state - you might want to keep a backup
        debugPrint("Error toggling like, reverting: $e");
      }

      TLoaders.errorSnackBar(
        context: context,
        title: "Error",
        message: 'Failed to update like: $e',
      );
    } finally {
      _likingPosts.remove(postId);
    }
  }

  /// Get like count for a specific post
  int getLikeCount(String postId) {
    final post = _tweets.firstWhereOrNull((p) => p.id == postId);
    return post?.likes.length ?? 0;
  }

  /// Check if current user liked a post
  bool isPostLiked(String postId, String userId) {
    final post = _tweets.firstWhereOrNull((p) => p.id == postId);
    return post?.isLiked(userId) ?? false;
  }

  /// Increment comment count for a specific post
  void incrementCommentCount(String postId) {
    final postIndex = _tweets.indexWhere((post) => post.id == postId);
    if (postIndex != -1) {
      final post = _tweets[postIndex];
      // Add a placeholder to the comments list to increment the count
      final updatedComments = List<String>.from(post.comments)..add('new');
      _tweets[postIndex] = post.copyWith(comments: updatedComments);
      notifyListeners();
      debugPrint("Comment count incremented for post: $postId");
    }
  }

  /// Decrement comment count for a specific post
  void decrementCommentCount(String postId) {
    final postIndex = _tweets.indexWhere((post) => post.id == postId);
    if (postIndex != -1) {
      final post = _tweets[postIndex];
      if (post.comments.isNotEmpty) {
        // Remove one item from the comments list to decrement the count
        final updatedComments = List<String>.from(post.comments)..removeLast();
        _tweets[postIndex] = post.copyWith(comments: updatedComments);
        notifyListeners();
        debugPrint("Comment count decremented for post: $postId");
      }
    }
  }

  Future<void> deletePost(BuildContext context, String postId) async {
    try {
      notifyListeners();
      final postApi = PostApi();

      final response = await postApi.deletePost(postId);

      if (response.success) {
        debugPrint("post deleted success");
        TLoaders.successSnackBar(
          context: context,
          title: "Success",
          message: "Post deleted successfully!",
        );

        await refreshPosts(context);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Failed to delete comment: ${e.toString()}");

      TLoaders.errorSnackBar(
        context: context,
        title: "Failed",
        message: e.toString(),
      );
      notifyListeners();
    }
  }

  void clearForm() {
    contentController.clear();

    _images.clear();
  }
}
