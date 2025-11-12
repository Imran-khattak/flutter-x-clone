import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/auth/controllers/login_controllers/login_controller.dart';
import 'package:x_clone/features/auth/signup/view/signup_screen.dart';
import 'package:x_clone/features/auth/signup/widgets/date_of_birth.dart';
import 'package:x_clone/features/auth/signup/widgets/password_field.dart';
import 'package:x_clone/features/auth/signup/widgets/signup_button.dart';
import 'package:x_clone/features/auth/signup/widgets/text_field.dart';
import 'package:x_clone/features/screens/home/widgets/action_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _dateController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Consumer<LoginController>(
            builder: (context, controller, child) {
              return Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    const _TwitterLogo(),
                    const SizedBox(height: 40),
                    const _HeaderText(),
                    const SizedBox(height: 8),
                    const _SubtitleText(),
                    const SizedBox(height: 50),

                    ModernTextField(
                      controller: controller.emailController,
                      label: 'Email Address',
                      hint: 'john@example.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    PasswordField(
                      controller: controller.passwordController,
                      obscurePassword: controller.obscurePassword,
                      onToggleVisibility: () => controller.togglePassword(),
                    ),

                    const SizedBox(height: 40),
                    AccountButton(
                      onPressed: () => controller.loginUser(context),
                      title: 'Sign In',
                    ),
                    const SizedBox(height: 30),

                    const _LoginPrompt(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _handleSignup() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text('Welcome, ${_nameController.text}!'),
            ],
          ),
          backgroundColor: const Color(0xFF1DA1F2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}

class _TwitterLogo extends StatelessWidget {
  const _TwitterLogo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/images/tlogo.png',
        height: 28,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.close, size: 28, color: Colors.black);
        },
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  const _HeaderText();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Welcome Back',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Color(0xFF14171A),
      ),
    );
  }
}

class _SubtitleText extends StatelessWidget {
  const _SubtitleText();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Sign in to continue',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 16, color: Color(0xFF657786)),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Don't have an account? ",
          style: TextStyle(color: Color(0xFF657786), fontSize: 15),
        ),
        GestureDetector(
          onTap: () => Get.to(() => SignupScreen()),
          child: const Text(
            'Signup',
            style: TextStyle(
              color: Color(0xFF1DA1F2),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
