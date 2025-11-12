import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:x_clone/features/controllers/post/post_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/features/models/post_model.dart';
import 'package:x_clone/features/screens/home/widgets/action_button.dart';
import 'package:x_clone/features/screens/home/widgets/like_button.dart';
import 'package:x_clone/features/screens/image_view/image_view_screen.dart';
import 'package:x_clone/features/screens/post_details/view/post_screen.dart';
import 'package:x_clone/features/screens/profile/view/profile_screen.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/helpers/time_stamp.dart';
import 'package:x_clone/utils/image/circular_image.dart';
import 'package:x_clone/utils/responsive/responsive_utils.dart';

class TweetCard extends StatelessWidget {
  final PostModel tweet;

  const TweetCard({Key? key, required this.tweet}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!, width: 0.5),
        ),
      ),
      padding: responsive.padding(all: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Get.to(
              () => ProfileScreen(
                username: tweet.user.username,
                userId: tweet.user.id,
              ),
            ),
            child: CircularImage(
              heigth: responsive.avatarSizeMedium,
              widht: responsive.avatarSizeMedium,
              isNetworkImage: true,
              image: tweet.user.profilePic.isNotEmpty
                  ? tweet.user.profilePic
                  : TImages.profilePlaceholder,
            ),
          ),
          SizedBox(width: responsive.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(responsive),
                SizedBox(height: responsive.spacing4),
                InkWell(
                  onTap: () => Get.to(() => TwitterPostPage(tweet: tweet)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tweet.content,
                        style: responsive.textStyle(
                          fontSize: 15,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                      if (tweet.images.isNotEmpty) ...[
                        SizedBox(height: responsive.spacing12),
                        _buildImagePreview(responsive),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: responsive.spacing12),
                _buildActionButtons(responsive),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ResponsiveUtils responsive) {
    return Row(
      children: [
        InkWell(
          onTap: () => Get.to(
            () => ProfileScreen(
              username: tweet.user.username,
              userId: tweet.user.id,
            ),
          ),
          child: Text(
            tweet.user.name,
            style: responsive.textStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        SizedBox(width: responsive.spacing4),
        SizedBox(width: responsive.spacing4),
        Flexible(
          child: Text(
            '@${tweet.user.username}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: responsive.textStyle(fontSize: 15, color: Colors.grey[600]),
          ),
        ),
        SizedBox(width: responsive.spacing4),
        Text(
          formatTimeAgoDetailed(tweet.createdAt),
          style: responsive.textStyle(fontSize: 15, color: Colors.grey[600]),
        ),
        const Spacer(),
        Consumer2<PostController, UserController>(
          builder: (context, postController, userController, child) {
            if (userController.user == null) {
              debugPrint("user is null while deleting post");
            }
            final user = userController.user!;
            final isMe = tweet.user.id == user.id;
            return isMe
                ? InkWell(
                    onTap: () {
                      _showDeleteConfirmation(context, responsive, tweet.id);
                    },
                    child: Icon(
                      Icons.more_vert,
                      color: Colors.grey[600],
                      size: responsive.iconSize(20),
                    ),
                  )
                : Icon(
                    Icons.more_vert,
                    color: Colors.grey[600],
                    size: responsive.iconSize(20),
                  );
          },
        ),
      ],
    );
  }

  Widget _buildImagePreview(ResponsiveUtils responsive) {
    final imageCount = tweet.images.length;

    if (imageCount == 1) {
      // Single image - full width
      return GestureDetector(
        onTap: () => _openImageViewer(0),
        child: ClipRRect(
          borderRadius: responsive.borderRadius(16),
          child: Container(
            height: responsive.responsiveValue(
              small: responsive.height(180),
              medium: responsive.height(200),
              large: responsive.height(220),
            ),
            width: double.infinity,
            child: CachedNetworkImage(
              imageUrl: tweet.images[0],
              fit: BoxFit.cover,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(color: Colors.grey[300]),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.error, color: Colors.grey),
              ),
            ),
          ),
        ),
      );
    } else {
      // Multiple images - grid layout
      return _buildImageGrid(responsive);
    }
  }

  Widget _buildImageGrid(ResponsiveUtils responsive) {
    final imageCount = tweet.images.length;
    final displayCount = imageCount > 4 ? 4 : imageCount;
    final remainingCount = imageCount - 4;

    final gridHeight = responsive.responsiveValue(
      small: responsive.height(180),
      medium: responsive.height(200),
      large: responsive.height(220),
    );

    return ClipRRect(
      borderRadius: responsive.borderRadius(16),
      child: Container(
        height: gridHeight,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: responsive.width(2),
            mainAxisSpacing: responsive.height(2),
            mainAxisExtent: gridHeight / 2 - responsive.height(1),
          ),
          itemCount: displayCount,
          itemBuilder: (context, index) {
            final isLastImage = index == 3 && remainingCount > 0;

            return GestureDetector(
              onTap: () => _openImageViewer(index),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: tweet.images[index],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(color: Colors.grey[300]),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[300],
                      child: Icon(
                        Icons.error,
                        color: Colors.grey,
                        size: responsive.iconSize(20),
                      ),
                    ),
                  ),
                  if (isLastImage)
                    Container(
                      color: Colors.black54,
                      child: Center(
                        child: Text(
                          '+$remainingCount',
                          style: responsive.textStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openImageViewer(int initialIndex) {
    Get.to(
      () => ImageViewerScreen(images: tweet.images, initialIndex: initialIndex),
    );
  }

  Widget _buildActionButtons(ResponsiveUtils responsive) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () => Get.to(() => TwitterPostPage(tweet: tweet)),
          child: ActionButton(
            icon: CupertinoIcons.chat_bubble,
            count: tweet.comments.length > 0 ? tweet.comments.length : null,
            color: Colors.grey[600]!,
          ),
        ),
        ActionButton(
          icon: Iconsax.repeat,
          count: tweet.reposts.length > 0 ? tweet.reposts.length : null,
          color: Colors.grey[600]!,
        ),
        Consumer<UserController>(
          builder: (context, controller, child) {
            if (controller.user == null) {
              print("user is null in like button");
              return SizedBox.shrink();
            } else if (controller.isLoading) {
              print("user laoding...");
              return SizedBox.shrink();
            } else {
              final user = controller.user!;
              return LikeButtons(postId: tweet.id, currentUserId: user.id);
            }
          },
        ),
        ActionButton(
          icon: Icons.bar_chart_outlined,
          count: tweet.views > 0 ? tweet.views : null,
          color: Colors.grey[600]!,
        ),
        Icon(
          Icons.share_outlined,
          color: Colors.grey[600],
          size: responsive.iconSize(18),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    ResponsiveUtils responsive,
    String id,
  ) {
    final postController = Provider.of<PostController>(context, listen: false);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: responsive.borderRadius(16),
        ),
        title: Text(
          'Delete Post',
          style: responsive.textStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this post? This action cannot be undone.',
          style: responsive.textStyle(fontSize: 16, color: Colors.grey[700]),
        ),
        actionsPadding: responsive.padding(horizontal: 16, vertical: 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: responsive.textStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              postController.deletePost(context, id);
            },
            child: Text(
              'Delete',
              style: responsive.textStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
