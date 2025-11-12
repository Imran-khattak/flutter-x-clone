import 'package:flutter/material.dart';
//import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/bottom_nav_bar.dart';

import 'package:x_clone/features/auth/controllers/auth_prodiver/auth_provider.dart';
import 'package:x_clone/features/screens/onboarding/view/onboarding_screen.dart';
import 'package:x_clone/utils/enums/enums.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // // Remove splash screen once auth state is determined
        // if (authProvider.authState != AuthState.initial) {
        //   FlutterNativeSplash.remove();
        // }

        // Handle different auth states
        switch (authProvider.authState) {
          case AuthState.initial:
          case AuthState.loading:
            // Show loading indicator
            return Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black54),
                ),
              ),
            );

          case AuthState.authenticated:
            return BottomNavBar();

          case AuthState.unauthenticated:
          case AuthState.error:
            // Show login screen
            return OnboardingScreen();
        }
      },
    );
  }
}
