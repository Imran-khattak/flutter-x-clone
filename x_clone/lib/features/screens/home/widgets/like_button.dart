import 'package:flutter/material.dart';
import 'package:like_button/like_button.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/controllers/post/post_controller.dart';

class LikeButtons extends StatelessWidget {
  final String postId;
  final String currentUserId;

  const LikeButtons({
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
          key: ValueKey(postId), // ✅ Use only postId as key (stable identifier)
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
            return Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? Colors.red : Colors.grey,
              size: 20,
            );
          },
          countBuilder: (count, isLiked, text) {
            if (count == 0) {
              return const SizedBox.shrink();
            }
            return Text(
              text,
              style: TextStyle(
                color: isLiked ? Colors.red : Colors.grey[700],
                fontWeight: isLiked ? FontWeight.w600 : FontWeight.normal,
              ),
            );
          },
          circleColor: const CircleColor(
            start: Color(0xffF95706),
            end: Color(0xffFC2903),
          ),
          bubblesColor: const BubblesColor(
            dotPrimaryColor: Color(0xffF95706),
            dotSecondaryColor: Color(0xffFC2903),
          ),
          likeCountAnimationType: LikeCountAnimationType.all,
          likeCountPadding: const EdgeInsets.only(left: 8),
        );
      },
    );
  }
}
