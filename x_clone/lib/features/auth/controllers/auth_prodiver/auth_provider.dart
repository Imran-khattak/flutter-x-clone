import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/data/repositories/user_api_service.dart';
import 'package:x_clone/data/services/storage_service.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/utils/enums/enums.dart';

class AuthProvider with ChangeNotifier {
  final UserApiService _apiService = UserApiService();

  AuthState _authState = AuthState.initial;
  UserModel? _user;
  String _errorMessage = '';

  AuthState get authState => _authState;
  UserModel? get user => _user;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _authState == AuthState.authenticated;
  bool get isLoading => _authState == AuthState.loading;

  AuthProvider() {
    _initializeAuth();
  }

  // CRITICAL: This must call notifyListeners()
  void setUserFromModel(UserModel user) {
    debugPrint("✅ Updated user: ${user.toJson()}");
    _user = user;
    notifyListeners();
    debugPrint("✅ notifyListeners() called");
  }

  Future<void> _initializeAuth() async {
    try {
      _setLoading();

      final token = await StorageService.getToken();
      final userdata = await StorageService.getUser();
      final userId = await StorageService.getUserId();

      debugPrint("User Token in authprovider: $token");
      debugPrint("User data in authprovider: ${userdata?.toJson()}");
      debugPrint("User id in authprovider: $userId");

      if (token != null && userdata != null && userId != null) {
        // Verify token with backend
        final response = await _apiService.checkAuth();

        debugPrint("📡AuthCheck Backend Response:");
        debugPrint("   Success: ${response.success}");
        debugPrint("   Message: ${response.message}");
        debugPrint("   Data: ${response.data}");

        if (response.success) {
          _user = UserModel.fromJson(response.data);
          _authState = AuthState.authenticated;
          _errorMessage = '';

          debugPrint("✅ User authenticated: $userId");

          // ✅ Initialize socket AFTER state is set
          notifyListeners();

          // Wait a bit for UI to be ready
          await Future.delayed(const Duration(milliseconds: 300));

          // Try to initialize socket with error handling
          try {
            if (Get.context != null) {
              final chatProvider = Provider.of<ChatProvider>(
                Get.context!,
                listen: false,
              );
              debugPrint("🔌 Initializing socket for user: $userId");
              chatProvider.initSocket(userId);
            } else {
              debugPrint("⚠️ Get.context is null, will retry socket init");
              // Store userId to initialize later
              _pendingSocketInit = userId;
            }
          } catch (e) {
            debugPrint("⚠️ Socket init failed: $e");
            _pendingSocketInit = userId;
          }

          return;
        } else {
          _authState = AuthState.unauthenticated;
          _errorMessage = response.message;
          notifyListeners();
          return;
        }
      } else {
        debugPrint("❌ No token or user data found");
        _authState = AuthState.unauthenticated;
        notifyListeners();
      }
    } catch (e) {
      _authState = AuthState.error;
      _errorMessage = 'An error occurred: ${e.toString()}';
      notifyListeners();

      debugPrint("AuthProvider error: $e");
    }
  }

  // Store userId if socket init needs to be retried
  String? _pendingSocketInit;

  // Call this method when context is available
  void retrySocketInitIfNeeded(BuildContext context) {
    if (_pendingSocketInit != null && _authState == AuthState.authenticated) {
      try {
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        debugPrint("🔄 Retrying socket init for user: $_pendingSocketInit");
        chatProvider.initSocket(_pendingSocketInit!);
        _pendingSocketInit = null;
      } catch (e) {
        debugPrint("⚠️ Socket retry failed: $e");
      }
    }
  }

  // Initialize socket after login
  Future<void> initSocketAfterLogin(BuildContext context) async {
    if (_user != null && _user!.id.isNotEmpty) {
      try {
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        debugPrint("🔌 Initializing socket after login: ${_user!.id}");
        chatProvider.initSocket(_user!.id);
      } catch (e) {
        debugPrint("⚠️ Socket init after login failed: $e");
      }
    }
  }

  // Call this on logout
  Future<void> logout(BuildContext context) async {
    try {
      // Disconnect socket first
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      chatProvider.disconnectSocket();
      debugPrint("🔌 Socket disconnected on logout");
    } catch (e) {
      debugPrint("⚠️ Socket disconnect error: $e");
    }

    // Clear user data
    _user = null;
    _authState = AuthState.unauthenticated;
    _errorMessage = '';
    _pendingSocketInit = null;

    // Clear storage
    await StorageService.clearAll();

    notifyListeners();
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
}
