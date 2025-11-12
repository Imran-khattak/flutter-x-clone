import 'package:flutter/material.dart';
import 'package:like_button/like_button.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/controllers/post/post_controller.dart';

class LikedButtons extends StatelessWidget {
  final String postId;
  final String currentUserId;

  const LikedButtons({
    super.key,
    required this.postId,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PostController>(
      builder: (context, postController, child) {
        // Get real-time like status and count from controller
        final isLiked = postController.isPostLiked(postId, currentUserId);
        final likeCount = postController.getLikeCount(postId);

        return LikeButton(
          key: ValueKey(postId),
          size: 20,
          isLiked: isLiked,
          likeCount: likeCount,
          onTap: (currentIsLiked) async {
            // Call the controller's toggleLike method
            await postController.toggleLike(context, postId, currentUserId);

            // Return the new state (opposite of current)
            return !currentIsLiked;
          },
          likeBuilder: (isLiked) {
            // Return empty container to hide the icon
            return const SizedBox.shrink();
          },
          countBuilder: (count, isLiked, text) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated count that updates
                count == 0
                    ? const SizedBox.shrink()
                    : AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: Text(
                          text,
                          key: ValueKey(
                            count,
                          ), // Key changes when count changes
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                const SizedBox(width: 4),
                // Static "Likes" text
                Text(
                  'Likes',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            );
          },
          // Disable all other animations
          circleColor: const CircleColor(
            start: Colors.transparent,
            end: Colors.transparent,
          ),
          bubblesColor: const BubblesColor(
            dotPrimaryColor: Colors.transparent,
            dotSecondaryColor: Colors.transparent,
          ),
          likeCountAnimationType: LikeCountAnimationType
              .none, // Disable like button's count animation
          likeCountPadding: const EdgeInsets.all(
            0,
          ), // Remove padding since no icon
          animationDuration: Duration.zero, // Disable tap animation
        );
      },
    );
  }
}
