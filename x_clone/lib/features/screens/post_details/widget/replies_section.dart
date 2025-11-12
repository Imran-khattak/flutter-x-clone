import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/controllers/comments/comments_controller.dart';
import 'package:x_clone/features/controllers/post/post_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/features/models/comment_model.dart';
import 'package:x_clone/features/screens/profile/view/profile_screen.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/image/circular_image.dart';

class RepliesSection extends StatelessWidget {
  final CommentModel comment;
  final String postAuthorusername;
  final String postId;
  const RepliesSection({
    super.key,
    required this.comment,
    required this.postAuthorusername,
    required this.postId,
  });

  void _showCommentOptions(BuildContext context) {
    final userController = Provider.of<UserController>(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Options
            comment.user.id == userController.user!.id
                ? _buildOption(
                    context,
                    icon: Icons.push_pin_outlined,
                    title: 'Pin to profile',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Implement pin to profile
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Pin to profile')));
                    },
                  )
                : _buildOption(
                    context,
                    icon: Icons.person_add,
                    title: 'Follow @${comment.user.username}',
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: Implement pin to profile
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Followed @${comment.user.username}'),
                        ),
                      );
                    },
                  ),

            comment.user.id == userController.user!.id
                ? _buildOption(
                    context,
                    icon: Iconsax.trash,
                    title: 'Delete reply',

                    onTap: () {
                      Navigator.pop(context);
                      _showDeleteConfirmation(context);
                    },
                  )
                : _buildOption(
                    context,
                    icon: Iconsax.flag,
                    title: 'Report reply',

                    onTap: () {
                      Navigator.pop(context);
                      _showDeleteConfirmation(context);
                    },
                  ),

            _buildOption(
              context,
              icon: Iconsax.note,
              title: 'Request Community Note',
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement request community note
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Request Community Note')),
                );
              },
            ),

            // Safe area padding at bottom
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final optionColor = color ?? Colors.black;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: optionColor, size: 24),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                color: optionColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    // Get controllers BEFORE opening the dialog
    final commentController = Provider.of<CommentsController>(
      context,
      listen: false,
    );
    final postController = Provider.of<PostController>(context, listen: false);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete Reply',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: Text(
          'Are you sure you want to delete this reply? This action cannot be undone.',
          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              commentController.deleteComment(
                context,
                comment.id,
                postId,
                onCommentDeleted: () {
                  postController.decrementCommentCount(postId);
                },
              );
            },
            child: Text(
              'Delete',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reply
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  InkWell(
                    onTap: () => Get.to(
                      () => ProfileScreen(
                        username: comment.user.username,
                        userId: comment.user.id,
                      ),
                    ),
                    child: CircularImage(
                      heigth: 40,
                      widht: 40,
                      isNetworkImage: true,
                      image: comment.user.profilePic.isNotEmpty
                          ? comment.user.profilePic
                          : TImages.profilePlaceholder,
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 40,
                    margin: const EdgeInsets.only(top: 4),
                    color: Colors.grey[200],
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          comment.user.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.verified, color: Colors.blue[600], size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '@${comment.user.username}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          ' · 11h',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () => _showCommentOptions(context),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Icon(
                              Icons.more_vert,
                              color: Colors.grey[600],
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Replying to @$postAuthorusername',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      comment.content,
                      style: TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
