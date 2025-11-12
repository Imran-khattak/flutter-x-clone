import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/bottom_nav_bar.dart';

import 'package:x_clone/features/auth/controllers/auth_prodiver/auth_provider.dart';
import 'package:x_clone/features/auth/controllers/login_controllers/login_controller.dart';
import 'package:x_clone/features/auth/controllers/signup_controller.dart/signup_controller.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/controllers/chat/message_controller.dart';
import 'package:x_clone/features/controllers/comments/comments_controller.dart';
import 'package:x_clone/features/controllers/notifications/notifications_controller.dart';
import 'package:x_clone/features/controllers/post/post_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/splash_screen.dart';

void main() {
  runApp(const MyApp());
  // runApp(
  //   DevicePreview(
  //     enabled: !kReleaseMode,
  //     builder: (context) => MyApp(), // Wrap your app
  //   ),
  // );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SignupController()),
        ChangeNotifierProvider(create: (_) => LoginController()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PostController()),
        ChangeNotifierProvider(create: (_) => UserController()),

        // ✅ Just create ChatProvider without initializing socket
        ChangeNotifierProvider(create: (_) => ChatProvider()),

        // MessageProvider depends on ChatProvider
        ChangeNotifierProxyProvider<ChatProvider, MessageProvider>(
          create: (context) =>
              MessageProvider(context.read<ChatProvider>().socketService),
          update: (context, chatProvider, previous) =>
              previous ?? MessageProvider(chatProvider.socketService),
        ),
        ChangeNotifierProvider(create: (_) => CommentsController()),
        ChangeNotifierProvider(create: (_) => NotificationsController()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        // useInheritedMediaQuery: true,
        // locale: DevicePreview.locale(context),
        // builder: DevicePreview.appBuilder,
        title: 'X',

        theme: ThemeData(
          brightness: Brightness.light,
          primaryColor: const Color(0xFF1DA1F2),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0.0,
          ),
        ),
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}
