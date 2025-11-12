import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:x_clone/features/controllers/post/post_controller.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/image/circular_image.dart';
import 'package:x_clone/utils/responsive/responsive_utils.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({Key? key}) : super(key: key);

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  int _characterCount = 0;
  final int _maxCharacters = 280;

  @override
  void initState() {
    super.initState();
    final controller = Provider.of<PostController>(context, listen: false);
    controller.contentController.addListener(() {
      setState(() {
        _characterCount = controller.contentController.text.length;
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Consumer<PostController>(
      builder: (context, postController, child) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            toolbarHeight: responsive.appBarHeight,
            leading: IconButton(
              icon: Icon(
                Icons.close,
                color: const Color(0xFF14171A),
                size: responsive.iconSize(24),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              Padding(
                padding: responsive.padding(all: 8),
                child: ElevatedButton(
                  onPressed:
                      (_characterCount > 0 ||
                              postController.images.isNotEmpty) &&
                          !postController.isLoading
                      ? () => postController.createPost(context)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1DA1F2),
                    disabledBackgroundColor: const Color(
                      0xFF1DA1F2,
                    ).withOpacity(0.5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: responsive.borderRadius(20),
                    ),
                    padding: responsive.padding(horizontal: 20),
                    elevation: 0,
                  ),
                  child: postController.isLoading
                      ? SizedBox(
                          width: responsive.width(20),
                          height: responsive.height(20),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          'Post',
                          style: responsive.textStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: responsive.padding(all: 16),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Profile Picture
                            Consumer<UserController>(
                              builder: (context, controller, child) {
                                if (controller.user == null) {
                                  return CircularImage(
                                    isNetworkImage: true,
                                    image: TImages.profilePlaceholder,
                                  );
                                }

                                final user = controller.user!;
                                return CircularImage(
                                  isNetworkImage: true,
                                  image: user.profilePic.isNotEmpty
                                      ? user.profilePic
                                      : TImages.profilePlaceholder,
                                );
                              },
                            ),
                            SizedBox(width: responsive.spacing12),
                            // Text Input
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextField(
                                    controller:
                                        postController.contentController,
                                    maxLines: null,
                                    maxLength: _maxCharacters,
                                    autofocus: true,
                                    decoration: InputDecoration(
                                      hintText: "What's happening?",
                                      hintStyle: responsive.textStyle(
                                        fontSize: 18,
                                        color: const Color(0xFF657786),
                                        fontWeight: FontWeight.w400,
                                      ),
                                      border: InputBorder.none,
                                      counterText: '',
                                    ),
                                    style: responsive.textStyle(
                                      fontSize: 18,
                                      color: const Color(0xFF14171A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Display selected images
                        if (postController.images.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(
                              top: responsive.spacing16,
                              left: responsive.width(60),
                            ),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: responsive.spacing8,
                                    mainAxisSpacing: responsive.spacing8,
                                  ),
                              itemCount: postController.images.length,
                              itemBuilder: (context, index) {
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: responsive.borderRadius(12),
                                      child: Image.file(
                                        postController.images[index],
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                    ),
                                    Positioned(
                                      top: responsive.spacing4,
                                      right: responsive.spacing4,
                                      child: InkWell(
                                        onTap: () {
                                          postController.images.removeAt(index);
                                          postController.notifyListeners();
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(
                                              0.6,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          padding: responsive.padding(all: 4),
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: responsive.iconSize(18),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // Divider
              const Divider(height: 1, color: Color(0xFFE1E8ED)),
              // Bottom Action Bar - sticks to bottom, moves with keyboard
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.spacing16,
                  vertical: responsive.spacing12,
                ),
                child: Row(
                  children: [
                    _ActionButton(
                      icon: Icons.image_outlined,
                      color: const Color(0xFF1DA1F2),
                      iconSize: responsive.iconSize(22),
                      onTap: () => postController.pickImages(context),
                    ),
                    SizedBox(width: responsive.spacing16),
                    _ActionButton(
                      icon: Icons.gif_box_outlined,
                      color: const Color(0xFF1DA1F2),
                      iconSize: responsive.iconSize(22),
                      onTap: () {},
                    ),
                    SizedBox(width: responsive.spacing16),
                    _ActionButton(
                      icon: Icons.poll_outlined,
                      color: const Color(0xFF1DA1F2),
                      iconSize: responsive.iconSize(22),
                      onTap: () {},
                    ),
                    SizedBox(width: responsive.spacing16),
                    _ActionButton(
                      icon: Icons.emoji_emotions_outlined,
                      color: const Color(0xFF1DA1F2),
                      iconSize: responsive.iconSize(22),
                      onTap: () {},
                    ),
                    SizedBox(width: responsive.spacing16),
                    _ActionButton(
                      icon: Icons.calendar_today_outlined,
                      color: const Color(0xFF1DA1F2),
                      iconSize: responsive.iconSize(22),
                      onTap: () {},
                    ),
                    SizedBox(width: responsive.spacing16),
                    _ActionButton(
                      icon: Icons.location_on_outlined,
                      color: const Color(0xFF1DA1F2),
                      iconSize: responsive.iconSize(22),
                      onTap: () {},
                    ),
                    const Spacer(),
                    // Character Counter
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: responsive.width(32),
                          height: responsive.width(32),
                          child: CircularProgressIndicator(
                            value: _characterCount / _maxCharacters,
                            strokeWidth: 2,
                            backgroundColor: const Color(0xFFE1E8ED),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _characterCount > _maxCharacters * 0.9
                                  ? Colors.red
                                  : const Color(0xFF1DA1F2),
                            ),
                          ),
                        ),
                        if (_characterCount > _maxCharacters * 0.8)
                          Text(
                            '${_maxCharacters - _characterCount}',
                            style: responsive.textStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _characterCount > _maxCharacters
                                  ? Colors.red
                                  : const Color(0xFF657786),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double iconSize;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.iconSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return InkWell(
      onTap: onTap,
      borderRadius: responsive.borderRadius(20),
      child: Padding(
        padding: responsive.padding(all: 4),
        child: Icon(icon, color: color, size: iconSize),
      ),
    );
  }
}
