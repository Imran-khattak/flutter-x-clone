import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/auth/controllers/signup_controller.dart/signup_controller.dart';
import 'package:x_clone/features/auth/login/view/login_screen.dart';
import 'package:x_clone/features/auth/signup/widgets/date_of_birth.dart';
import 'package:x_clone/features/auth/signup/widgets/password_field.dart';
import 'package:x_clone/features/auth/signup/widgets/signup_button.dart';
import 'package:x_clone/features/auth/signup/widgets/text_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Consumer<SignupController>(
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
                      controller: controller.nameController,
                      label: 'Full Name',
                      hint: 'John Doe',
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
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
                    const SizedBox(height: 20),
                    DateOfBirthField(
                      controller: controller.dateOfBirthController,
                      onTap: () => _selectDate(
                        context,
                        controller.dateOfBirthController,
                      ),
                    ),
                    const SizedBox(height: 40),
                    AccountButton(
                      onPressed: () => controller.signUpUser(context),
                      title: 'Sign Up',
                    ),
                    const SizedBox(height: 30),
                    const _TermsText(),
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

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController dateOfBirth,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF1DA1F2)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dateOfBirth.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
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
      'Create Account',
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
      'Join millions of people sharing ideas',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 16, color: Color(0xFF657786)),
    );
  }
}

class _TermsText extends StatelessWidget {
  const _TermsText();

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(fontSize: 13, color: Color(0xFF657786), height: 1.5),
        children: [
          TextSpan(text: 'By signing up, you agree to our '),
          TextSpan(
            text: 'Terms',
            style: TextStyle(
              color: Color(0xFF1DA1F2),
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(text: ', '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(
              color: Color(0xFF1DA1F2),
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(text: ', and '),
          TextSpan(
            text: 'Cookie Use',
            style: TextStyle(
              color: Color(0xFF1DA1F2),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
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
          'Already have an account? ',
          style: TextStyle(color: Color(0xFF657786), fontSize: 15),
        ),
        GestureDetector(
          onTap: () => Get.to(() => LoginScreen()),
          child: const Text(
            'Log in',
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
