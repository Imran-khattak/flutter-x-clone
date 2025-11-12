import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/data/repositories/post_api.dart';
import 'package:x_clone/data/repositories/user_api_service.dart';
import 'package:x_clone/data/services/storage_service.dart';
import 'package:x_clone/features/auth/login/view/login_screen.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/models/post_model.dart';
import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/enums/enums.dart';
import 'package:x_clone/utils/popups/fullscreen.dart';
import 'package:x_clone/utils/snackbars/custom_snackbar.dart';

class UserController with ChangeNotifier {
  final UserApiService _apiService = UserApiService();
  final formKey = GlobalKey<FormState>();
  final searchController = TextEditingController();
  final nameController = TextEditingController();

  final profileBioController = TextEditingController();
  final locationController = TextEditingController();
  final websiteController = TextEditingController();

  AuthState _authState = AuthState.initial;
  List<PostModel> _posts = [];
  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = []; // For search results
  UserModel? _user;
  UserModel? _publichProfile;
  String _errorMessage = '';
  String selectedProfilePic = '';
  String selectedBannerPic = '';

  // Image files
  File? _profileImage;
  File? _bannerImage;
  bool _isFollowLoading = false;
  AuthState get authState => _authState;
  UserModel? get user => _user;
  UserModel? get publichProfile => _publichProfile;
  List<PostModel> get posts => _posts;
  List<UserModel> get allUers => _allUsers;
  List<UserModel> get filteredUsers =>
      _filteredUsers; // Getter for filtered users
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _authState == AuthState.authenticated;
  bool get isLoading => _authState == AuthState.loading;
  File? get profileImage => _profileImage;
  File? get bannerImage => _bannerImage;
  bool get isFollowLoading => _isFollowLoading;

  // Search users
  void searchUsers(String query) {
    if (query.isEmpty) {
      _filteredUsers = List.from(_allUsers);
    } else {
      final lowerQuery = query.toLowerCase();
      _filteredUsers = _allUsers.where((user) {
        final nameLower = user.name.toLowerCase();
        final usernameLower = user.username.toLowerCase();
        final bioLower = (user.profileBio ?? '').toLowerCase();

        return nameLower.contains(lowerQuery) ||
            usernameLower.contains(lowerQuery) ||
            bioLower.contains(lowerQuery);
      }).toList();
    }
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    searchController.clear();
    _filteredUsers = List.from(_allUsers);
    notifyListeners();
  }

  // Pick profile image
  Future<void> pickProfileImage() async {
    try {
      debugPrint('picking profile image is called:');
      final result = await FilePicker.platform.pickFiles(allowMultiple: false);

      if (result != null && result.files.single.path != null) {
        _profileImage = File(result.files.single.path!);
        selectedProfilePic = _profileImage!.path;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error picking profile image: $e');
    }
  }

  // Pick banner image
  Future<void> pickBannerImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(allowMultiple: false);

      if (result != null && result.files.single.path != null) {
        _bannerImage = File(result.files.single.path!);
        selectedBannerPic = _bannerImage!.path;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error picking banner image: $e');
    }
  }

  // Clear selected images
  void clearImages() {
    _profileImage = null;
    _bannerImage = null;
    notifyListeners();
  }

  // Check if any field has changed
  bool hasChanges() {
    if (_user == null) return false;

    return _profileImage != null ||
        _bannerImage != null ||
        nameController.text.trim() != _user!.name ||
        profileBioController.text.trim() != (_user!.profileBio ?? '') ||
        locationController.text.trim() != (_user!.location ?? '') ||
        websiteController.text.trim() != (_user!.website ?? '');
  }

  // Update user profile
  Future<void> updateUserProfile(BuildContext context) async {
    // Check if any field has changed
    if (!hasChanges()) {
      return;
    }

    try {
      _setLoading();
      debugPrint("profile image: $_profileImage");
      debugPrint("banner image: $_bannerImage");

      final response = await _apiService.updateUserProfile(
        context: context,
        profileImage: _profileImage,
        bannerImage: _bannerImage,
        location: locationController.text.trim(),
        name: nameController.text.trim(),
        profileBio: profileBioController.text.trim(),
        website: websiteController.text.trim(),
      );

      if (response.success) {
        // Update local user data

        await fetchPublicUser(context, user!.id);

        _authState = AuthState.authenticated;
        _errorMessage = '';
        Get.back();
        // Clear form and images
        clearForm();

        notifyListeners();

        TLoaders.successSnackBar(
          context: context,
          title: "Success!",
          message: response.message ?? "Profile updated successfully",
        );
      } else {
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();

        TLoaders.errorSnackBar(
          context: context,
          title: "Update Failed",
          message: _errorMessage,
        );
        debugPrint("Update Failed: $_errorMessage");
      }
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Update profile error: $e");
    }
  }

  // Fetch Alluser profile
  Future<void> fetchAllUsers(BuildContext context) async {
    try {
      _setLoading();

      final response = await _apiService.getAllUserProfile();
      debugPrint("all user fetched response : ${response.success}");

      if (response.success && response.data != null) {
        final userData = response.data['user'];

        if (userData is List) {
          _allUsers = userData.map((data) => UserModel.fromJson(data)).toList();
          _filteredUsers = List.from(_allUsers); // Initialize filtered list

          debugPrint("all user fetched successfully");
          _authState = AuthState.authenticated;
          _errorMessage = '';
          notifyListeners();
        } else {
          debugPrint("No all user data found in response");
          _authState = AuthState.unauthenticated;
          _errorMessage = 'No all user data found in response';
          notifyListeners();
        }
      } else {
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Getting all user error: $e");
    }
  }

  // Fetch user profile
  Future<void> fetchUser(BuildContext context) async {
    try {
      _setLoading();
      final userId = await StorageService.getUserId();
      debugPrint("User id in getting profile: $userId");

      if (userId == null) {
        _authState = AuthState.unauthenticated;
        _errorMessage = 'No user ID found';
        notifyListeners();
        return;
      }

      final response = await _apiService.getUserProfile(userId);
      debugPrint("user fetched response : ${response.success}");
      debugPrint("user fetched response data : ${response.data}");

      if (response.success && response.data != null) {
        final userData = response.data['user'];

        if (userData != null) {
          _user = UserModel.fromJson(userData);

          // Pre-fill form fields with existing data
          nameController.text = _user?.name ?? '';
          profileBioController.text = _user?.profileBio ?? '';
          locationController.text = _user?.location ?? '';
          websiteController.text = _user?.website ?? '';

          debugPrint("user fetched successfully");
          _authState = AuthState.authenticated;
          _errorMessage = '';
          notifyListeners();
        } else {
          debugPrint("No user data found in response");
          _authState = AuthState.unauthenticated;
          _errorMessage = 'No user data found in response';
          notifyListeners();
        }
      } else {
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Getting user error: $e");
    }
  }

  // Follow/Unfollow user with real-time updates
  Future<void> followUnfollowUser(BuildContext context, String userId) async {
    try {
      _isFollowLoading = true;
      notifyListeners();

      final response = await _apiService.followandUnfollowUser(userId);

      if (response.success && response.data != null) {
        final data = response.data['data'];

        if (data != null) {
          final isNowFollowing = data['isFollowing'] as bool;
          final currentUserId = _user?.id ?? '';

          // Update public profile - both counts and lists
          if (_publichProfile != null && _publichProfile!.id == userId) {
            List<String> updatedFollowersList = List.from(
              _publichProfile!.followersList,
            );

            if (isNowFollowing) {
              // Add current user to followers list if not already there
              if (!updatedFollowersList.contains(currentUserId)) {
                updatedFollowersList.add(currentUserId);
              }
            } else {
              // Remove current user from followers list
              updatedFollowersList.remove(currentUserId);
            }

            _publichProfile = _publichProfile!.copyWith(
              followers: data['targetUserFollowersCount'] as int,
              following: data['targetUserFollowingCount'] as int,
              followersList: updatedFollowersList,
            );
          }

          // Update current user's following list and count
          if (_user != null) {
            List<String> updatedFollowingList = List.from(_user!.followingList);

            if (isNowFollowing) {
              // Add target user to following list if not already there
              if (!updatedFollowingList.contains(userId)) {
                updatedFollowingList.add(userId);
              }
            } else {
              // Remove target user from following list
              updatedFollowingList.remove(userId);
            }

            _user = _user!.copyWith(
              following: data['currentUserFollowingCount'] as int,
              followingList: updatedFollowingList,
            );
          }

          _isFollowLoading = false;
          notifyListeners();

          TLoaders.successSnackBar(
            context: context,
            title: "Success!",
            message: "Action completed successfully",
          );
        }
      } else {
        _isFollowLoading = false;
        notifyListeners();

        TLoaders.errorSnackBar(
          context: context,
          title: "Action Failed",
          message: response.message,
        );
      }
    } catch (e) {
      _isFollowLoading = false;
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: 'An error occurred: ${e.toString()}',
      );

      debugPrint("Follow/Unfollow error: $e");
    }
  }

  // Fetch publich user profile
  Future<void> fetchPublicUser(BuildContext context, String userId) async {
    try {
      _setLoading();

      if (userId == null) {
        _authState = AuthState.unauthenticated;
        _errorMessage = 'No user ID found';
        notifyListeners();
        return;
      }

      final response = await _apiService.getUserProfile(userId);
      debugPrint("public user fetched response : ${response.success}");
      debugPrint("public user fetched response data : ${response.data}");

      if (response.success && response.data != null) {
        final userData = response.data['user'];

        if (userData != null) {
          _publichProfile = UserModel.fromJson(userData);

          debugPrint("public user fetched successfully");
          _authState = AuthState.authenticated;
          _errorMessage = '';
          notifyListeners();
        } else {
          debugPrint("No public user data found in response");
          _authState = AuthState.unauthenticated;
          _errorMessage = 'No public user data found in response';
          notifyListeners();
        }
      } else {
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Getting public user error: $e");
    }
  }

  // Fetch user post
  Future<void> getUserPost(BuildContext context, String username) async {
    try {
      _posts.clear();
      _setLoading();

      final postApi = PostApi();
      final response = await postApi.getuserPost(username);
      debugPrint("user post response : ${response.success}");
      debugPrint("user post data : ${response.data}");

      if (response.success && response.data != null) {
        final postData = response.data['posts'];

        if (postData is List) {
          _posts = postData.map((post) => PostModel.fromJson(post)).toList();

          debugPrint("📱 user side Loaded ${_posts.length} posts");
          debugPrint("my posts list: ${_posts.length}");

          debugPrint("user post fetched successfully");
          _authState = AuthState.authenticated;
          _errorMessage = '';
          notifyListeners();
        } else {
          debugPrint("No user posts found in response");
          _authState = AuthState.unauthenticated;
          _errorMessage = 'No user post found in response';
          notifyListeners();
        }
      } else {
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Getting user post error: $e");
    }
  }

  Future<List<String>> getAllUsernames() async {
    List<String> list = [];
    try {
      _setLoading();
      final response = await _apiService.getAllusernames();
      debugPrint("all usernames response : ${response.success}");
      debugPrint("all usernames  data : ${response.data}");

      if (response.success && response.data != null) {
        final usernames = response.data['usernames'];

        // Fix: Cast List<dynamic> to List<String>
        list = List<String>.from(usernames);

        debugPrint("all usernames in list : $list");
        _authState = AuthState.authenticated;
        _errorMessage = response.message;
        notifyListeners();
      } else {
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();
      }
    } catch (e) {
      _authState = AuthState.error;
      notifyListeners();
      debugPrint("all usernames error : $e");
      return [];
    }
    return list;
  }

  Future<void> userLogout(BuildContext context) async {
    try {
      _setLoading();
      TFullScreenLoader.openLoadingDialog(
        context,
        "We are processing your information...",
        TImages.docerAnimation,
      );

      await StorageService.clearAll();
      TFullScreenLoader.stopLoading();
      Get.to(() => LoginScreen());
      TLoaders.successSnackBar(
        context: context,
        title: "All Set 🎉",
        message: "Account loggout successfully",
      );
      final chatProvider = context.read<ChatProvider>();
      chatProvider.disconnectSocket();
      _setLoading();
      notifyListeners();
    } catch (e) {}
  }

  // Clear form
  void clearForm() {
    nameController.clear();
    profileBioController.clear();
    locationController.clear();
    websiteController.clear();
    clearImages();
  }

  void _setLoading() {
    _authState = AuthState.loading;
    _errorMessage = '';
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    searchController.dispose();
    nameController.dispose();
    profileBioController.dispose();
    locationController.dispose();
    super.dispose();
  }
}
