import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:x_clone/features/controllers/comments/comments_controller.dart';
import 'package:x_clone/features/controllers/post/post_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/features/models/post_model.dart';
import 'package:x_clone/features/screens/home/widgets/action_button.dart';
import 'package:x_clone/features/screens/home/widgets/like_button.dart';
import 'package:x_clone/features/screens/image_view/image_view_screen.dart';
import 'package:x_clone/features/screens/post_details/widget/liked_button.dart';
import 'package:x_clone/features/screens/post_details/widget/replies_section.dart';
import 'package:x_clone/features/screens/profile/view/profile_screen.dart';
import 'package:x_clone/features/screens/profile/widgets/follow_button.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/helpers/time_stamp.dart';
import 'package:x_clone/utils/image/circular_image.dart';

class TwitterPostPage extends StatefulWidget {
  final PostModel tweet;
  const TwitterPostPage({super.key, required this.tweet});

  @override
  State<TwitterPostPage> createState() => _TwitterPostPageState();
}

class _TwitterPostPageState extends State<TwitterPostPage> {
  bool isBookmarked = false;

  void toggleBookmark() {
    setState(() {
      isBookmarked = !isBookmarked;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final commentController = Provider.of<CommentsController>(
        context,
        listen: false,
      );
      // Fetch comments when the screen loads
      commentController.getComments(context, widget.tweet.id);
    });
  }

  @override
  void dispose() {
    // Clear comments when leaving the screen
    final commentController = Provider.of<CommentsController>(
      context,
      listen: false,
    );
    commentController.clearComments();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Post',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey[200], height: 1),
        ),
      ),
      body: // Replace your entire body property with this:
      Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Post Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[100]!, width: 8),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Section
                        Row(
                          children: [
                            InkWell(
                              onTap: () => Get.to(
                                () => ProfileScreen(
                                  username: widget.tweet.user.username,
                                  userId: widget.tweet.user.id,
                                ),
                              ),
                              child: CircularImage(
                                heigth: 40,
                                widht: 40,
                                isNetworkImage: true,
                                image: widget.tweet.user.profilePic.isNotEmpty
                                    ? widget.tweet.user.profilePic
                                    : TImages.profilePlaceholder,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 150,
                                    child: Text(
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      widget.tweet.user.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '@${widget.tweet.user.username}',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Consumer<UserController>(
                              builder: (context, controller, child) {
                                if (controller!.user == null) {
                                  debugPrint(
                                    "user is when check follow button in post details page",
                                  );
                                }
                                final user = controller.user!;
                                return user.id == widget.tweet.user.id
                                    ? SizedBox.shrink()
                                    : FollowButton(
                                        userId: widget.tweet.user.id,
                                      );
                              },
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.more_vert, color: Colors.grey[600]),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Post Content
                        Text(
                          widget.tweet.content,
                          style: TextStyle(fontSize: 16, height: 1.5),
                        ),

                        if (widget.tweet.images.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _buildImagePreview(),
                        ],

                        const SizedBox(height: 16),
                        // Timestamp and Views
                        Row(
                          children: [
                            Text(
                              formatDateTime(widget.tweet.createdAt),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              ' · ',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const Text(
                              '27.6K',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              ' Views',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Stats
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Colors.grey[200]!),
                              bottom: BorderSide(color: Colors.grey[200]!),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                '14',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                ' Reposts',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 20),
                              const Text(
                                '2',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                ' Quotes',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 10),

                              Consumer<UserController>(
                                builder: (context, controller, child) {
                                  if (controller.user == null) {
                                    print("user is null in like button");
                                  }

                                  final user = controller.user!;
                                  return LikedButtons(
                                    postId: widget.tweet.id,
                                    currentUserId: user.id,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        // Bookmarks
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.grey[200]!),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text(
                                '381',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                ' Bookmarks',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Action Buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: _buildActionButtons(),
                        ),
                      ],
                    ),
                  ),
                  // Replies Section
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Most relevant replies',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.grey[600],
                        ),
                      ],
                    ),
                  ),

                  Consumer<CommentsController>(
                    builder: (context, controller, child) {
                      if (controller.isLoading) {
                        return Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.lightBlueAccent,
                            ),
                          ),
                        );
                      } else {
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.comments.length,
                          itemBuilder: (context, index) {
                            final comment = controller.comments[index];
                            return RepliesSection(
                              postId: widget.tweet.id,
                              comment: comment,
                              postAuthorusername: widget.tweet.user.username,
                            );
                          },
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          // Reply Input at Bottom - THIS IS THE KEY FIX
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
            child: SafeArea(
              top: false,
              child: Consumer2<CommentsController, UserController>(
                builder: (context, controller, userController, child) {
                  if (userController.user == null) {
                    print("user is null commenting");
                  }
                  final user = userController.user!;
                  return Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.comment,
                          decoration: InputDecoration(
                            hintText: 'Post your reply',
                            border: InputBorder.none,
                            hintStyle: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          final postController = Provider.of<PostController>(
                            context,
                            listen: false,
                          );

                          controller.craeteComments(
                            context,
                            widget.tweet.id,
                            user,
                            onCommentAdded: () {
                              postController.incrementCommentCount(
                                widget.tweet.id,
                              );
                            },
                          );
                        },
                        child: controller.isLoadingReply
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.lightBlueAccent,
                                    ),
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.send,
                                color: Colors.blue[500],
                                size: 24,
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    final imageCount = widget.tweet.images.length;

    if (imageCount == 1) {
      // Single image - full width
      return GestureDetector(
        onTap: () => _openImageViewer(0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 200,
            width: double.infinity,
            child: CachedNetworkImage(
              imageUrl: widget.tweet.images[0],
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
      return _buildImageGrid();
    }
  }

  Widget _buildImageGrid() {
    final imageCount = widget.tweet.images.length;
    final displayCount = imageCount > 4 ? 4 : imageCount;
    final remainingCount = imageCount - 4;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 200,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
            mainAxisExtent: 100,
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
                    imageUrl: widget.tweet.images[index],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(color: Colors.grey[300]),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.error,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
                  if (isLastImage)
                    Container(
                      color: Colors.black54,
                      child: Center(
                        child: Text(
                          '+$remainingCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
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
      () => ImageViewerScreen(
        images: widget.tweet.images,
        initialIndex: initialIndex,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Consumer<PostController>(
      builder: (context, postController, child) {
        // Get the latest tweet data from PostController
        final currentTweet = postController.tweets.firstWhere(
          (tweet) => tweet.id == widget.tweet.id,
          orElse: () => widget.tweet, // Fallback to widget.tweet if not found
        );

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ActionButton(
              icon: CupertinoIcons.chat_bubble,
              count: currentTweet.comments.isNotEmpty
                  ? currentTweet.comments.length
                  : null,
              color: Colors.grey[600]!,
            ),
            ActionButton(
              icon: Iconsax.repeat,
              count: currentTweet.reposts.isNotEmpty
                  ? currentTweet.reposts.length
                  : null,
              color: Colors.grey[600]!,
            ),
            Consumer<UserController>(
              builder: (context, controller, child) {
                if (controller.user == null) {
                  print("user is null in like button");
                }

                final user = controller.user!;
                return LikeButtons(
                  postId: currentTweet.id,
                  currentUserId: user.id,
                );
              },
            ),
            ActionButton(
              icon: Icons.bar_chart_outlined,
              count: currentTweet.views > 0 ? currentTweet.views : null,
              color: Colors.grey[600]!,
            ),
            Icon(Icons.share_outlined, color: Colors.grey[600], size: 18),
          ],
        );
      },
    );
  }
}
