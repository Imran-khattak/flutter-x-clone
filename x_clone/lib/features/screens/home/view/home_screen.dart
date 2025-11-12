import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/controllers/post/post_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/features/screens/create_post/view/creating_post.dart';
import 'package:x_clone/features/screens/home/widgets/tweet_card.dart';
import 'package:x_clone/features/screens/profile/view/profile_screen.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/image/circular_image.dart';
import 'package:x_clone/utils/responsive/responsive_utils.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  final ScrollController _scrollController = ScrollController();
  bool _isVisible = true;
  String? userId;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);

    if (!_hasInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final postController = Provider.of<PostController>(
          context,
          listen: false,
        );
        final controller = Provider.of<UserController>(context, listen: false);

        controller.fetchUser(context);
        postController.getAllPost(context);

        _hasInitialized = true;
      });
    }
  }

  void _scrollListener() {
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      if (_isVisible) {
        setState(() => _isVisible = false);
      }
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      if (!_isVisible) {
        setState(() => _isVisible = true);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      drawer: _buildDrawer(responsive),
      appBar: _isVisible
          ? AppBar(
              toolbarHeight: responsive.appBarHeight,
              title: Image.asset(
                'assets/images/tlogo.png',
                height: responsive.height(28),
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.close,
                    size: responsive.iconSize(28),
                    color: Colors.black,
                  );
                },
              ),
              centerTitle: true,
              leading: Builder(
                builder: (context) => Padding(
                  padding: responsive.padding(all: 8),
                  child: GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Consumer<UserController>(
                      builder: (context, controller, child) {
                        if (controller.user == null) {
                          return CircularImage(
                            heigth: responsive.avatarSizeMedium,
                            widht: responsive.avatarSizeMedium,
                            isNetworkImage: true,
                            image: TImages.profilePlaceholder,
                          );
                        }

                        final user = controller.user!;
                        return CircularImage(
                          heigth: responsive.avatarSizeMedium,
                          widht: responsive.avatarSizeMedium,
                          isNetworkImage: true,
                          image: user.profilePic.isNotEmpty
                              ? user.profilePic
                              : TImages.profilePlaceholder,
                        );
                      },
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    Icons.settings_outlined,
                    size: responsive.iconSize(24),
                  ),
                  onPressed: () {},
                ),
              ],
            )
          : null,
      body: Column(
        children: [
          if (_isVisible) _buildTabBar(responsive),
          Expanded(
            child: Consumer<PostController>(
              builder: (context, controller, child) {
                if (controller.isLoading && !controller.hasLoadedOnce) {
                  return Center(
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
                  );
                } else if (controller.tweets.isEmpty &&
                    controller.hasLoadedOnce) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.article_outlined,
                          size: responsive.iconSize(64),
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: responsive.spacing16),
                        Text(
                          'No posts yet',
                          style: responsive.textStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return RefreshIndicator(
                    backgroundColor: Colors.white,
                    color: Colors.lightBlueAccent,
                    onRefresh: () => controller.refreshPosts(context),
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: controller.tweets.length,
                      itemBuilder: (context, index) {
                        final tweet = controller.tweets[index];
                        return TweetCard(tweet: tweet);
                      },
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _isVisible
          ? FloatingActionButton(
              onPressed: () => Get.to(() => const CreatePostScreen()),
              backgroundColor: const Color(0xFF1DA1F2),
              child: Icon(
                Iconsax.add,
                color: Colors.white,
                size: responsive.iconSize(24),
              ),
            )
          : null,
    );
  }

  Widget _buildDrawer(ResponsiveUtils responsive) {
    return Consumer<UserController>(
      builder: (context, controller, child) {
        if (controller.user == null) {
          return Drawer(
            child: Container(
              color: Colors.white,
              child: Center(
                child: Text(
                  'Unable to load user profile',
                  style: responsive.textStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          );
        }

        final user = controller.user!;
        return Drawer(
          width: responsive.responsiveValue(
            small: responsive.screenWidth * 0.85,
            medium: responsive.screenWidth * 0.8,
            large: responsive.screenWidth * 0.75,
          ),
          child: Container(
            color: Colors.white,
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        Padding(
                          padding: responsive.padding(all: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CircularImage(
                                    heigth: responsive.avatarSizeLarge,
                                    widht: responsive.avatarSizeLarge,
                                    isNetworkImage: true,
                                    image: user.profilePic.isNotEmpty
                                        ? user.profilePic
                                        : TImages.profilePlaceholder,
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.grey[300]!,
                                        width: 1,
                                      ),
                                    ),
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.settings_outlined,
                                        size: responsive.iconSize(20),
                                      ),
                                      onPressed: () {},
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: responsive.spacing12),
                              Text(
                                user.name,
                                style: responsive.textStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: responsive.spacing4),
                              Text(
                                '@${user.username}',
                                style: responsive.textStyle(
                                  fontSize: 15,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: responsive.spacing12),
                              Row(
                                children: [
                                  Text(
                                    '${user.following}',
                                    style: responsive.textStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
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
                                  SizedBox(width: responsive.spacing16),
                                  Text(
                                    '${user.followers}',
                                    style: responsive.textStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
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
                            ],
                          ),
                        ),
                        Divider(
                          height: 1,
                          thickness: 0.5,
                          color: Colors.grey[300],
                        ),
                        _buildDrawerItem(
                          responsive,
                          onPressed: () {
                            Navigator.pop(context);
                            Get.to(
                              () => ProfileScreen(
                                username: user.username,
                                userId: user.id,
                              ),
                            );
                          },
                          icon: Iconsax.user,
                          'Profile',
                        ),
                        _buildDrawerItem(
                          responsive,
                          image: 'assets/images/logo.png',
                          'Premium',
                        ),
                        _buildDrawerItem(
                          responsive,
                          icon: CupertinoIcons.chat_bubble,
                          'Chat',
                          badge: 'Beta',
                        ),
                        _buildDrawerItem(
                          responsive,
                          icon: Icons.bookmark_outline,
                          'Bookmarks',
                        ),
                        _buildDrawerItem(
                          responsive,
                          icon: Icons.work_outline,
                          'Jobs',
                        ),
                        _buildDrawerItem(
                          responsive,
                          icon: Iconsax.document,
                          'Lists',
                        ),
                        _buildDrawerItem(
                          responsive,
                          icon: Iconsax.microphone,
                          'Spaces',
                        ),
                        _buildDrawerItem(
                          responsive,
                          icon: Icons.monetization_on_outlined,
                          'Monetization',
                        ),
                        _buildDrawerItem(
                          responsive,
                          onPressed: () => controller.userLogout(context),
                          icon: Iconsax.logout,
                          'Logout',
                        ),
                        Divider(
                          height: 1,
                          thickness: 0.5,
                          color: Colors.grey[300],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey[300]!, width: 0.5),
                      ),
                    ),
                    child: _buildDrawerItem(
                      responsive,
                      icon: Icons.wb_sunny_outlined,
                      'Settings & Support',
                      trailing: Icon(
                        Icons.keyboard_arrow_down,
                        size: responsive.iconSize(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDrawerItem(
    ResponsiveUtils responsive,
    String title, {
    IconData? icon,
    VoidCallback? onPressed,
    String? image,
    String? badge,
    Widget? trailing,
  }) {
    return ListTile(
      contentPadding: responsive.padding(horizontal: 16, vertical: 4),
      leading: image != null
          ? Image.asset(image, height: responsive.height(18))
          : Icon(icon, color: Colors.black, size: responsive.iconSize(26)),
      title: Text(
        title,
        style: responsive.textStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
      trailing: badge != null
          ? Container(
              padding: responsive.padding(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1DA1F2),
                borderRadius: responsive.borderRadius(12),
              ),
              child: Text(
                badge,
                style: responsive.textStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            )
          : trailing,
      onTap: onPressed,
    );
  }

  Widget _buildTabBar(ResponsiveUtils responsive) {
    return Container(
      key: const ValueKey('tabBar'),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          _buildTab(responsive, 'For you', 0),
          _buildTab(responsive, 'Following', 1),
        ],
      ),
    );
  }

  Widget _buildTab(ResponsiveUtils responsive, String text, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: responsive.padding(vertical: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected
                    ? const Color(0xFF1DA1F2)
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: responsive.textStyle(
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.black : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
