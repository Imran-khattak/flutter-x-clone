import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:x_clone/features/controllers/user_controller/user_controller.dart';

class FollowButton extends StatelessWidget {
  final String userId;

  const FollowButton({Key? key, required this.userId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<UserController>(
      builder: (context, controller, child) {
        // Check if current user is following this profile
        final isFollowing = controller.user?.isFollowing(userId) ?? false;

        return ElevatedButton(
          onPressed: controller.isFollowLoading
              ? null
              : () => controller.followUnfollowUser(context, userId),
          style: ElevatedButton.styleFrom(
            backgroundColor: isFollowing ? Colors.white : Colors.black,
            // foregroundColor: isFollowing ? Colors.black : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: isFollowing
                  ? BorderSide(color: Colors.black)
                  : BorderSide.none,
            ),
          ),
          child: controller.isFollowLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  isFollowing ? 'Following' : 'Follow',
                  style: TextStyle(
                    color: isFollowing ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        );
      },
    );
  }
}
