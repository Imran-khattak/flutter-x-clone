import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/bottom_nav_bar.dart';
import 'package:x_clone/data/services/storage_service.dart';
import 'package:x_clone/data/repositories/user_api_service.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/features/screens/home/view/home_screen.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/enums/enums.dart';
import 'package:x_clone/utils/popups/fullscreen.dart';
import 'package:x_clone/utils/snackbars/custom_snackbar.dart';

class LoginController with ChangeNotifier {
  final UserApiService _apiService = UserApiService();
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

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

  Future<void> loginUser(BuildContext context) async {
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
      final existUser = UserModel(
        id: '',
        name: '',
        website: '',
        username: '',
        bannerPic: '',
        email: emailController.text,
        password: passwordController.text,
        profilePic: '',
        profileBio: '',
        location: '',
        dateOfBirth: DateTime.now(),
        createdAt: DateTime.now(),
        following: 0,
        followers: 0,
      );
      final response = await _apiService.login(existUser);

      if (response.success && response.data != null) {
        debugPrint("User id in signup: ${response.data['_id']}");
        final userId = response.data['_id'];

        debugPrint("User jwt Token In signup Controller : ${response.token}");
        await StorageService.storeUserId(userId);

        final user = UserModel.fromJson(response.data);
        await _setAuthData(response.token!, user);

        _user = user;
        debugPrint("user logged in");
        _authState = AuthState.authenticated;
        _errorMessage = '';
        final chatProvider = context.read<ChatProvider>();
        chatProvider.initSocket(userId);
        TFullScreenLoader.stopLoading();
        Get.to(() => BottomNavBar());
        TLoaders.successSnackBar(
          context: context,
          title: "All Set🎉",
          message: "Logged in successfully",
        );
        notifyListeners();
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

      debugPrint("Login error: $e");
    }
  }

  void _setLoading() {
    _authState = AuthState.loading;
    _errorMessage = '';
    notifyListeners();
  }

  Future<void> _setAuthData(String token, UserModel user) async {
    await StorageService.storeToken(token);
    await StorageService.storeUser(user);
    _user = user;
    _authState = AuthState.authenticated;
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }
}
