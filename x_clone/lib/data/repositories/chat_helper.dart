// lib/features/helpers/chat_helper.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/features/screens/chat/view/chat_screen.dart';

class ChatHelper {
  // Method to start a new chat with a user
  static Future<void> startChatWithUser(
    BuildContext context,
    String userId,
    UserModel otherUser,
  ) async {
    final chatProvider = context.read<ChatProvider>();

    // Show loading dialog
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    // Get or create chat room
    final room = await chatProvider.getOrCreateChatRoom(userId);

    // Close loading dialog
    Get.back();

    if (room != null) {
      // Navigate to chat screen
      Get.to(() => ChatScreen(roomId: room.roomId, otherUser: otherUser));
    } else {
      // Show error
      Get.snackbar(
        'Error',
        'Failed to start chat',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Alternative: If you already have the user's data from a profile screen
  static Future<void> startChatFromProfile(
    BuildContext context,
    UserModel user,
  ) async {
    await startChatWithUser(context, user.id, user);
  }
}
