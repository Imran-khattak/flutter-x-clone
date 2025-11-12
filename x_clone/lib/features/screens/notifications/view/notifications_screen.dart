import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/controllers/notifications/notifications_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/features/models/notifications_model.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/enums/enums.dart';
import 'package:x_clone/utils/helpers/time_stamp.dart';
import 'package:x_clone/utils/image/circular_image.dart';
import 'package:x_clone/utils/responsive/responsive_utils.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Provider.of<NotificationsController>(
        context,
        listen: false,
      );
      controller.getAllNotifications(context);
    });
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: responsive.appBarHeight,
        title: Text(
          'Notifications',
          style: responsive.textStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        leading: Padding(
          padding: responsive.padding(all: 8),
          child: Consumer<UserController>(
            builder: (context, controller, child) {
              return CircularImage(
                heigth: responsive.avatarSizeMedium,
                widht: responsive.avatarSizeMedium,
                isNetworkImage: true,
                image: controller.user!.profilePic.isNotEmpty
                    ? controller.user!.profilePic
                    : TImages.profilePlaceholder,
              );
            },
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: Colors.black,
              size: responsive.iconSize(24),
            ),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(responsive.height(48)),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.blue,
                indicatorWeight: 3,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey[600],
                labelStyle: responsive.textStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: 'All'),
                  Tab(text: 'Verified'),
                  Tab(text: 'Mentions'),
                ],
              ),
              Container(height: 1, color: Colors.grey[200]),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllNotifications(responsive),
          _buildEmptyState(responsive, isVerified: true),
          _buildEmptyState(responsive, isMentions: true),
        ],
      ),
    );
  }

  Widget _buildAllNotifications(ResponsiveUtils responsive) {
    return Consumer<NotificationsController>(
      builder: (context, controller, child) {
        final notifications = controller.notifications;
        print("in not screen count : ${notifications.length}");
        if (controller.isLoading) {
          return Center(
            child: SizedBox(
              width: responsive.width(30),
              height: responsive.width(30),
              child: const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.lightBlue),
              ),
            ),
          );
        } else if (notifications.isEmpty) {
          return _buildEmptyState(responsive);
        } else {
          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (context, index) =>
                Divider(height: 1, thickness: 1, color: Colors.grey[200]),
            itemBuilder: (context, index) {
              return NotificationTile(notification: notifications[index]);
            },
          );
        }
      },
    );
  }

  Widget _buildEmptyState(
    ResponsiveUtils responsive, {
    bool isMentions = false,
    bool isVerified = false,
  }) {
    return Center(
      child: Padding(
        padding: responsive.padding(all: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Nothing to see here — yet',
              style: responsive.textStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            SizedBox(height: responsive.spacing8),
            Text(
              isMentions
                  ? 'When someone mentions you, you\'ll find it here.'
                  : isVerified
                  ? 'Notifications from verified accounts will show up here.'
                  : 'When someone likes, replies, or follows you, you\'ll see it here.',
              textAlign: TextAlign.center,
              style: responsive.textStyle(
                fontSize: 15,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const NotificationTile({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return InkWell(
      onTap: () {},
      child: Container(
        padding: responsive.padding(all: 16),
        color: Colors.white,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon + Avatar
            SizedBox(
              width: responsive.avatarSizeMedium,
              height: responsive.avatarSizeMedium,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: _buildNotificationIcon(responsive),
                  ),
                  if (notification.type != NotificationType.comment)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: _buildAvatar(
                        responsive,
                        responsive.responsiveValue(
                          small: 26,
                          medium: 28,
                          large: 30,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: responsive.spacing12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Single avatar for other types
                  if (notification.type != NotificationType.like ||
                      notification.post == null ||
                      notification.post!.likes.length <= 1)
                    _buildAvatar(
                      responsive,
                      responsive.responsiveValue(
                        small: 30,
                        medium: 32,
                        large: 36,
                      ),
                    ),
                  SizedBox(height: responsive.spacing4),
                  // Notification text
                  _buildNotificationText(responsive),
                  // Post preview or comment content
                  if (notification.hasPost ||
                      notification.type == NotificationType.comment) ...[
                    SizedBox(height: responsive.spacing4),
                    _buildContentPreview(context, responsive),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Iconsax.trash,
                color: Colors.red[600],
                size: responsive.iconSize(20),
              ),
              onPressed: () {
                _showDeleteConfirmation(context, responsive, notification.id);
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              splashRadius: responsive.width(20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(ResponsiveUtils responsive) {
    IconData icon;
    Color color;

    switch (notification.type) {
      case NotificationType.follow:
        icon = Icons.person;
        color = Colors.blue;
        break;
      case NotificationType.like:
        icon = Icons.favorite;
        color = Colors.pink;
        break;
      case NotificationType.comment:
        return Container();
    }

    double iconSize = responsive.responsiveValue(
      small: 26,
      medium: 28,
      large: 30,
    );

    return Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: responsive.iconSize(16)),
    );
  }

  Widget _buildAvatar(ResponsiveUtils responsive, double size) {
    return CircleAvatar(
      radius: size / 2,
      backgroundImage: NetworkImage(
        notification.from.profilePic.isNotEmpty
            ? notification.from.profilePic
            : 'https://via.placeholder.com/150',
      ),
    );
  }

  Widget _buildNotificationText(ResponsiveUtils responsive) {
    String text = '';
    String action = '';

    switch (notification.type) {
      case NotificationType.follow:
        text = '${notification.from.name}   followed you';
        break;
      case NotificationType.like:
        final likesCount = notification.post?.likes.length ?? 1;
        if (likesCount > 1) {
          text = '${notification.from.name} and ${likesCount - 1} others';
          action = ' liked your post';
        } else {
          text = notification.from.name;
          action = ' liked your post';
        }
        break;
      case NotificationType.comment:
        text = '${notification.from.name} @${notification.from.username}';
        action = ' · ${formatTimeAgoDetailed(notification.createdAt)}';
        break;
    }

    return RichText(
      text: TextSpan(
        style: responsive.textStyle(fontSize: 15, color: Colors.black),
        children: [
          TextSpan(
            text: text,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (action.isNotEmpty)
            TextSpan(
              text: action,
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.normal,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContentPreview(
    BuildContext context,
    ResponsiveUtils responsive,
  ) {
    String content = '';
    String targertUser = '';

    if (notification.type == NotificationType.comment) {
      content = notification.post?.content ?? '';
      targertUser = Provider.of<UserController>(
        context,
        listen: false,
      ).user!.username;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Replying to ',
                style: responsive.textStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                '@$targertUser',
                style: responsive.textStyle(
                  fontSize: 14,
                  color: Colors.lightBlue,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.spacing4),
          Text(content, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      );
    } else {
      content = notification.post?.content ?? '';
      return Text(content, maxLines: 3, overflow: TextOverflow.ellipsis);
    }
  }

  void _showDeleteConfirmation(
    BuildContext context,
    ResponsiveUtils responsive,
    String id,
  ) {
    final notController = Provider.of<NotificationsController>(
      context,
      listen: false,
    );
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: responsive.borderRadius(16),
        ),
        title: Text(
          'Delete Notification',
          style: responsive.textStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this notification? This action cannot be undone.',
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
              notController.deleteNotifications(context, id);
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
