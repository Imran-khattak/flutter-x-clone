import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/data/services/storage_service.dart';
import 'package:x_clone/data/repositories/user_api_service.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/features/screens/home/view/home_screen.dart';
import 'package:x_clone/features/screens/profile/view/set_username.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/enums/enums.dart';
import 'package:x_clone/utils/popups/fullscreen.dart';
import 'package:x_clone/utils/snackbars/custom_snackbar.dart';
import 'package:intl/intl.dart';

class SignupController with ChangeNotifier {
  final UserApiService _apiService = UserApiService();
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final dateOfBirthController = TextEditingController();

  AuthState _authState = AuthState.initial;
  UserModel? _user;
  String _errorMessage = '';

  AuthState get authState => _authState;
  UserModel? get user => _user;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _authState == AuthState.authenticated;
  bool get isLoading => _authState == AuthState.loading;
  bool _obscurePassword = true;
  bool get obscurePassword => _obscurePassword;

  void togglePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<void> signUpUser(BuildContext context) async {
    try {
      // Validate form
      if (!formKey.currentState!.validate()) {
        return;
      }
      _setLoading();
      TFullScreenLoader.openLoadingDialog(
        context,
        "We are processing your information...",
        TImages.docerAnimation,
      );
      // Parse the date from DD/MM/YYYY format
      DateTime dateOfBirth;
      try {
        final dateFormat = DateFormat('dd/MM/yyyy');
        dateOfBirth = dateFormat.parse(dateOfBirthController.text);
      } catch (e) {
        throw FormatException(
          'Invalid date format. Please use DD/MM/YYYY format.',
        );
      }
      final newUser = UserModel(
        id: '',
        username: '',
        website: '',
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
        profilePic: '',
        profileBio: '',
        bannerPic: '',
        location: '',
        createdAt: DateTime.now(),
        dateOfBirth: dateOfBirth,
        following: 0,
        followers: 0,
      );

      final response = await _apiService.signUp(newUser);
      debugPrint("Signup response: ${response.success}");
      if (response.success && response.data != null) {
        debugPrint("User id in signup: ${response.data['_id']}");
        final userId = response.data['_id'];

        debugPrint("User jwt Token In signup Controller : ${response.token}");
        await StorageService.storeUserId(userId);

        final user = UserModel.fromJson(response.data);

        debugPrint("Use Data while saving in local storage: $user");
        await _setAuthData(response.token!, user);

        _user = user;
        debugPrint("user signed up");
        _authState = AuthState.authenticated;
        _errorMessage = '';
        final chatProvider = context.read<ChatProvider>();
        chatProvider.initSocket(userId);
        TFullScreenLoader.stopLoading();
        Get.to(() => UsernameSetupScreen());
        TLoaders.successSnackBar(
          context: context,
          title: "All Set 🎉",
          message: "Account created successfully",
        );
        notifyListeners();
        return;
      } else {
        TFullScreenLoader.stopLoading();
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();
        return;
      }
    } catch (e) {
      TFullScreenLoader.stopLoading();
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      // Show error to user
      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("Signup error: $e");
    }
  }

  Future<void> setUpUserName(BuildContext context, String username) async {
    try {
      _setLoading();
      TFullScreenLoader.openLoadingDialog(
        context,
        "We are processing your information...",
        TImages.docerAnimation,
      );

      final response = await _apiService.setUpuserName(username);
      debugPrint("username setup response: ${response.success}");
      if (response.success && response.data != null) {
        debugPrint("username is setup");
        _authState = AuthState.authenticated;
        _errorMessage = '';
        TFullScreenLoader.stopLoading();
        Get.to(() => HomeScreen());
        TLoaders.successSnackBar(
          context: context,
          title: "All Set 🎉",
          message: "Account created successfully",
        );
        notifyListeners();
        return;
      } else {
        TFullScreenLoader.stopLoading();
        _authState = AuthState.error;
        _errorMessage = response.message;
        notifyListeners();
        return;
      }
    } catch (e) {
      TFullScreenLoader.stopLoading();
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      // Show error to user
      TLoaders.errorSnackBar(
        context: context,
        title: "Oh Snap!",
        message: _errorMessage,
      );

      debugPrint("setup username error: $e");
    }
  }

  void _setLoading() {
    _authState = AuthState.loading;
    _errorMessage = '';
    notifyListeners();
  }

  Future<void> _setAuthData(String token, UserModel user) async {
    debugPrint("💾 Storing authentication data...");
    await StorageService.storeToken(token);
    await StorageService.storeUser(user);
    debugPrint("✅ Auth data stored successfully");
    _user = user;
    _authState = AuthState.authenticated;
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    dateOfBirthController.dispose();
    super.dispose();
  }
}
