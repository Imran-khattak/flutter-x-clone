import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:x_clone/data/repositories/chat_helper.dart';
import 'package:x_clone/data/services/storage_service.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/features/screens/chat/view/chat_screen.dart';
import 'package:x_clone/features/screens/home/widgets/tweet_card.dart';
import 'package:x_clone/features/screens/profile/view/edit_profile.dart';
import 'package:x_clone/features/screens/profile/widgets/follow_button.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/shimmer/profile_header_shimmer.dart';
import 'package:x_clone/utils/shimmer/profile_shimmer.dart';
import 'package:x_clone/utils/responsive/responsive_utils.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  final String username;
  const ProfileScreen({Key? key, required this.username, required this.userId})
    : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? currentUserId;

  @override
  void initState() {
    super.initState();
    getUserId();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Provider.of<UserController>(context, listen: false);
      controller.fetchPublicUser(context, widget.userId);
      controller.getUserPost(context, widget.username);
    });
  }

  void getUserId() async {
    currentUserId = await StorageService.getUserId();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: responsive.responsiveValue(
                small: responsive.height(180),
                medium: responsive.height(200),
                large: responsive.height(220),
              ),
              pinned: true,
              backgroundColor: Colors.white,
              leading: Container(
                margin: responsive.margin(all: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: responsive.iconSize(24),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              actions: [
                Container(
                  margin: responsive.margin(all: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.search,
                      color: Colors.white,
                      size: responsive.iconSize(24),
                    ),
                    onPressed: () {},
                  ),
                ),
                Container(
                  margin: responsive.margin(all: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.more_vert,
                      color: Colors.white,
                      size: responsive.iconSize(24),
                    ),
                    onPressed: () {},
                  ),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Consumer<UserController>(
                  builder: (context, controller, child) {
                    if (controller.isLoading) {
                      return ProfileHeaderShimmer(isMe: true);
                    }
                    if (controller.user == null) {
                      return const SizedBox.shrink();
                    }
                    final user = controller.publichProfile != null
                        ? controller.publichProfile!
                        : controller.user!;

                    final isMe = (currentUserId == user.id);

                    final bannerHeight = responsive.responsiveValue(
                      small: responsive.height(120),
                      medium: responsive.height(140),
                      large: responsive.height(160),
                    );

                    final avatarRadius = responsive.responsiveValue(
                      small: 36.0,
                      medium: 40.0,
                      large: 44.0,
                    );

                    final avatarTop = bannerHeight - (avatarRadius / 2);
                    final buttonTop =
                        avatarTop + avatarRadius + responsive.height(10);

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: bannerHeight,
                          decoration: const BoxDecoration(
                            color: Colors.lightBlue,
                          ),
                          width: double.infinity,
                          child: Image.network(
                            user.bannerPic.isNotEmpty
                                ? user.bannerPic
                                : TImages.bannerPlaceholder,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: avatarTop,
                          left: responsive.width(16),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: responsive.width(4),
                              ),
                            ),
                            child: CircleAvatar(
                              radius: avatarRadius,
                              backgroundColor: Colors.white,
                              backgroundImage: NetworkImage(
                                user.profilePic.isNotEmpty
                                    ? user.profilePic
                                    : TImages.profilePlaceholder,
                              ),
                            ),
                          ),
                        ),
                        isMe
                            ? Positioned(
                                top: buttonTop,
                                right: responsive.width(16),
                                child: OutlinedButton(
                                  onPressed: () =>
                                      Get.to(() => EditProfileScreen()),
                                  style: OutlinedButton.styleFrom(
                                    padding: responsive.padding(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                    side: BorderSide(
                                      color: Colors.grey,
                                      width: responsive.width(1.5),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: responsive.borderRadius(25),
                                    ),
                                  ),
                                  child: Text(
                                    'Edit Profile',
                                    style: responsive.textStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              )
                            : Positioned(
                                top: buttonTop,
                                right: responsive.width(16),
                                child: FollowButton(userId: user.id),
                              ),

                        if (!isMe)
                          Positioned(
                            top: buttonTop + 5,
                            right: responsive.width(135),
                            child: Consumer<ChatProvider>(
                              builder: (context, chatProvider, child) {
                                final targetUser = controller.publichProfile!;
                                final currentUser = controller.user!;
                                return GestureDetector(
                                  onTap: () async {
                                    print('=== STARTING CHAT DEBUG ===');
                                    print('Current User ID: ${currentUser.id}');
                                    print(
                                      'Current User Name: ${currentUser.name}',
                                    );
                                    print(
                                      'Target User ID: ${targetUser.id}',
                                    ); // Fixed: added target ID
                                    print(
                                      'Target User Name: ${targetUser.name}',
                                    );
                                    try {
                                      // Show loading
                                      Get.dialog(
                                        const Center(
                                          child: CircularProgressIndicator(
                                            color: Color(0xFF1DA1F2),
                                          ),
                                        ),
                                        barrierDismissible: false,
                                      );

                                      final useModel = UserModel(
                                        id: targetUser.id,
                                        username: targetUser.username,
                                        name: targetUser.name,
                                        profilePic: targetUser.profilePic,
                                        password: '',
                                        profileBio: '',
                                        bannerPic: '',
                                        location: '',
                                        followersList: [],
                                        followers: 0,
                                        following: 0,
                                        followingList: [],
                                        email: '',
                                        website: '',
                                        dateOfBirth: DateTime.now(),
                                        createdAt: DateTime.now(),
                                      );

                                      // Get or create chat room
                                      final room = await chatProvider
                                          .getOrCreateChatRoom(targetUser.id);

                                      // Close loading
                                      Get.back();

                                      if (room != null) {
                                        print(
                                          "✅ Room created successfully: ${room.roomId}",
                                        );
                                        // Navigate to chat
                                        Get.to(
                                          () => ChatScreen(
                                            roomId: room.roomId,
                                            otherUser: useModel,
                                          ),
                                        );
                                      } else {
                                        print('Failed to start chat');

                                        Get.snackbar(
                                          'Error',
                                          'Failed to start chat',
                                          backgroundColor: Colors.red,
                                          colorText: Colors.white,
                                          snackPosition: SnackPosition.BOTTOM,
                                        );
                                      }
                                    } catch (e) {
                                      // Close loading if open
                                      if (Get.isDialogOpen ?? false) {
                                        Get.back();
                                      }
                                      print("error : ${e.toString()}");

                                      Get.snackbar(
                                        'Error',
                                        'Unable to start chat: ${e.toString()}',
                                        backgroundColor: Colors.red,
                                        colorText: Colors.white,
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                    }
                                  },
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.grey.shade300,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.mail_outline,
                                      color: Color(0xFF1DA1F2),
                                      size: 22,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ];
        },
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Consumer<UserController>(
                builder: (context, userController, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileInfo(context, userController),
                      _buildFollowersInfo(context, userController),
                      _buildTabBar(context),
                    ],
                  );
                },
              ),
            ),
            Consumer<UserController>(
              builder: (context, controller, child) {
                final responsive = context.responsive;
                if (controller.isLoading) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: responsive.padding(vertical: 20),
                        child: SizedBox(
                          width: responsive.width(30),
                          height: responsive.width(30),
                          child: const CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.lightBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                } else if (controller.posts.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: responsive.padding(vertical: 20),
                        child: Text(
                          "User post will show here",
                          style: responsive.textStyle(
                            fontSize: 15,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  );
                } else {
                  return SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final tweet = controller.posts[index];
                      return TweetCard(tweet: tweet);
                    }, childCount: controller.posts.length),
                  );
                }
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF1DA1F2),
        child: Icon(
          Icons.add,
          color: Colors.white,
          size: context.responsive.iconSize(24),
        ),
      ),
    );
  }

  Widget _buildProfileInfo(BuildContext context, UserController controller) {
    final responsive = context.responsive;

    if (controller.isLoading) {
      return ProfileShimmer();
    }

    if (controller.user == null) {
      return Padding(
        padding: responsive.padding(horizontal: 16, vertical: 10),
        child: Center(
          child: Text(
            'Unable to load user profile',
            style: responsive.textStyle(fontSize: 15, color: Colors.grey[600]),
          ),
        ),
      );
    }

    final user = controller.publichProfile != null
        ? controller.publichProfile!
        : controller.user!;
    final joinDate = DateFormat(
      'MMMM yyyy',
    ).format(DateTime.parse(user.createdAt.toString()));

    return Padding(
      padding: responsive.padding(left: 16, right: 16, top: 10, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                controller.isLoading ? "Loading..." : user.name,
                style: responsive.textStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: responsive.spacing4),
              Container(
                padding: responsive.padding(all: 2),
                decoration: const BoxDecoration(
                  color: Color(0xFFFDB714),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: responsive.iconSize(16),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.spacing4),
          Text(
            '@${user.username}',
            style: responsive.textStyle(fontSize: 15, color: Colors.grey[600]),
          ),
          SizedBox(height: responsive.spacing12),
          RichText(
            text: TextSpan(
              style: responsive.textStyle(
                fontSize: 15,
                color: Colors.black,
                height: 1.4,
              ),
              children: [TextSpan(text: user.profileBio ?? '')],
            ),
          ),
          SizedBox(height: responsive.spacing12),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: responsive.iconSize(16),
                color: Colors.grey[600],
              ),
              SizedBox(width: responsive.spacing4),
              Text(
                user.location ?? 'Santa Clara, CA',
                style: responsive.textStyle(
                  fontSize: 15,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(width: responsive.spacing12),
              user.website.isNotEmpty
                  ? Row(
                      children: [
                        Icon(
                          Icons.link,
                          size: responsive.iconSize(16),
                          color: Colors.grey[600],
                        ),
                        SizedBox(width: responsive.spacing4),
                        InkWell(
                          onTap: () => _launchURL(user.website),
                          borderRadius: responsive.borderRadius(4),
                          child: Padding(
                            padding: responsive.padding(
                              horizontal: 2,
                              vertical: 2,
                            ),
                            child: SizedBox(
                              width: responsive.width(160),
                              child: Text(
                                user.website,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: responsive.textStyle(
                                  fontSize: 15,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : SizedBox.shrink(),
            ],
          ),
          SizedBox(height: responsive.spacing8),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: responsive.iconSize(16),
                color: Colors.grey[600],
              ),
              SizedBox(width: responsive.spacing4),
              Text(
                controller.isLoading ? "Loading..." : "Joined $joinDate",
                style: responsive.textStyle(
                  fontSize: 15,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _launchURL(String urlString) async {
    // Ensure the URL has a proper scheme
    String url = urlString;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final Uri uri = Uri.parse(url);

    try {
      // Check if the URL can be launched
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication, // Opens in external browser
        );
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      print('Error launching URL: $e');
      // Optional: Show a snackbar or dialog to inform the user
    }
  }

  Widget _buildFollowersInfo(BuildContext context, UserController controller) {
    final responsive = context.responsive;

    if (controller.isLoading) {
      return const SizedBox.shrink();
    }

    if (controller.user == null) {
      return Padding(
        padding: responsive.padding(horizontal: 16, vertical: 10),
        child: Center(
          child: Text(
            'Unable to load user profile',
            style: responsive.textStyle(fontSize: 15, color: Colors.grey[600]),
          ),
        ),
      );
    }

    final user = controller.publichProfile != null
        ? controller.publichProfile!
        : controller.user!;

    return Padding(
      padding: responsive.padding(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${user.following}',
                style: responsive.textStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: responsive.spacing4),
              Text(
                'Following',
                style: responsive.textStyle(
                  fontSize: 15,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(width: responsive.spacing20),
              Text(
                '${user.followers}',
                style: responsive.textStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: responsive.spacing4),
              Text(
                'Followers',
                style: responsive.textStyle(
                  fontSize: 15,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.spacing12),
          Row(
            children: [
              _buildFollowerAvatar(
                context,
                'https://randomuser.me/api/portraits/men/1.jpg',
              ),
              _buildFollowerAvatar(
                context,
                'https://randomuser.me/api/portraits/women/2.jpg',
              ),
              _buildFollowerAvatar(
                context,
                'https://randomuser.me/api/portraits/men/3.jpg',
              ),
              SizedBox(width: responsive.spacing8),
              Expanded(
                child: Text(
                  'Followed by Aether, Piyush Garg, Thomas Kurian, and 8 others',
                  style: responsive.textStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFollowerAvatar(BuildContext context, String url) {
    final responsive = context.responsive;
    final avatarSize = responsive.responsiveValue(
      small: 11.0,
      medium: 12.0,
      large: 13.0,
    );

    return Container(
      margin: responsive.margin(right: 4),
      child: CircleAvatar(
        radius: avatarSize,
        backgroundImage: NetworkImage(url),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final responsive = context.responsive;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!, width: 0.5),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFF1DA1F2),
        indicatorWeight: 3,
        labelStyle: responsive.textStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: responsive.textStyle(
          fontSize: 15,
          fontWeight: FontWeight.normal,
        ),
        tabs: const [
          Tab(text: 'Posts'),
          Tab(text: 'Affiliates'),
          Tab(text: 'Replies'),
          Tab(text: 'Highlights'),
        ],
      ),
    );
  }
}
