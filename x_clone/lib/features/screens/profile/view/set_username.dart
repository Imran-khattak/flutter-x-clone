import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/auth/controllers/signup_controller.dart/signup_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/utils/common/sizes.dart';

class UsernameSetupScreen extends StatefulWidget {
  const UsernameSetupScreen({Key? key}) : super(key: key);

  @override
  State<UsernameSetupScreen> createState() => _UsernameSetupScreenState();
}

class _UsernameSetupScreenState extends State<UsernameSetupScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  bool _isChecking = false;
  bool? _isAvailable;
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  List<String> _takenUsernames = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = Provider.of<UserController>(context, listen: false);
      _takenUsernames = await controller.getAllUsernames();
    });
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();

    _usernameController.addListener(_onUsernameChanged);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onUsernameChanged() {
    if (_usernameController.text.isEmpty) {
      setState(() {
        _isAvailable = null;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _isChecking = true;
      _isAvailable = null;
      _errorMessage = null;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;

      final username = _usernameController.text.toLowerCase();

      if (username.length < 3) {
        setState(() {
          _isChecking = false;
          _isAvailable = false;
          _errorMessage = 'Username must be at least 3 characters';
        });
        return;
      }

      if (username.length > 15) {
        setState(() {
          _isChecking = false;
          _isAvailable = false;
          _errorMessage = 'Username must be 15 characters or less';
        });
        return;
      }

      if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
        setState(() {
          _isChecking = false;
          _isAvailable = false;
          _errorMessage = 'Only letters, numbers, and underscores allowed';
        });
        return;
      }

      if (_takenUsernames.contains(username)) {
        setState(() {
          _isChecking = false;
          _isAvailable = false;
          _errorMessage = 'This username is already taken';
        });
      } else {
        setState(() {
          _isChecking = false;
          _isAvailable = true;
          _errorMessage = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    print("username list : ${_takenUsernames}");
    return Consumer<SignupController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: TSizes.spaceBtwSections * 2),

                          // Title
                          const Text(
                            'What should we call you?',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Subtitle
                          Text(
                            'Your @username is unique. You can always change it later.',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 40),

                          // Username input field
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getInputBorderColor(),
                                width: 2,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '@',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: TextField(
                                      controller: _usernameController,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: 'username',
                                        border: InputBorder.none,
                                        hintStyle: TextStyle(
                                          color: Colors.grey,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[a-zA-Z0-9_]'),
                                        ),
                                        LengthLimitingTextInputFormatter(15),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _buildStatusIcon(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Status message
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: _buildStatusMessage(),
                          ),

                          // Add spacing to push button down when keyboard is hidden
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.3,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Button stays at bottom
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isAvailable == true
                                ? () => controller.setUpUserName(
                                    context,
                                    _usernameController.text,
                                  )
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              disabledBackgroundColor: Colors.grey[300],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _isAvailable == true
                                    ? Colors.white
                                    : Colors.grey[500],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getInputBorderColor() {
    if (_usernameController.text.isEmpty) {
      return Colors.grey[300]!;
    }
    if (_isChecking) {
      return Colors.blue[200]!;
    }
    if (_isAvailable == true) {
      return Colors.green[400]!;
    }
    if (_isAvailable == false) {
      return Colors.red[400]!;
    }
    return Colors.grey[300]!;
  }

  Widget _buildStatusIcon() {
    if (_usernameController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_isChecking) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[400]!),
        ),
      );
    }

    if (_isAvailable == true) {
      return Icon(Icons.check_circle, color: Colors.green[600], size: 24);
    }

    if (_isAvailable == false) {
      return Icon(Icons.cancel, color: Colors.red[600], size: 24);
    }

    return const SizedBox.shrink();
  }

  Widget _buildStatusMessage() {
    if (_usernameController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_isChecking) {
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          'Checking availability...',
          key: const ValueKey('checking'),
          style: TextStyle(
            fontSize: 14,
            color: Colors.blue[700],
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    if (_isAvailable == true) {
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Row(
          children: [
            Icon(Icons.check, size: 16, color: Colors.green[700]),
            const SizedBox(width: 4),
            Text(
              '@${_usernameController.text} is available!',
              key: const ValueKey('available'),
              style: TextStyle(
                fontSize: 14,
                color: Colors.green[700],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_isAvailable == false && _errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Row(
          children: [
            Icon(Icons.error_outline, size: 16, color: Colors.red[700]),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _errorMessage!,
                key: ValueKey(_errorMessage),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.red[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
