import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/controllers/user_controller/user_controller.dart';
import 'package:x_clone/features/models/user_model.dart';
import 'package:x_clone/features/screens/profile/view/profile_screen.dart';
import 'package:x_clone/utils/common/images.dart';
import 'package:x_clone/utils/image/circular_image.dart';
import 'package:x_clone/utils/responsive/responsive_utils.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Provider.of<UserController>(context, listen: false);
      controller.fetchAllUsers(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      body: Consumer<UserController>(
        builder: (context, controller, child) {
          return SafeArea(
            child: Column(
              children: [
                // Header with search bar
                Container(
                  padding: responsive.padding(all: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: responsive.padding(horizontal: 16),
                          height: responsive.responsiveValue(
                            small: responsive.height(44),
                            medium: responsive.height(46),
                            large: responsive.height(48),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: responsive.borderRadius(24),
                          ),
                          child: TextField(
                            controller: controller.searchController,
                            onChanged: (value) => controller.searchUsers(value),
                            style: responsive.textStyle(
                              fontSize: 15,
                              color: Colors.blue,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Search X',
                              hintStyle: responsive.textStyle(
                                fontSize: 15,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                      ),
                      controller.searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.close,
                                size: responsive.iconSize(24),
                              ),
                              onPressed: () => controller.clearSearch(),
                            )
                          : const SizedBox.shrink(),
                    ],
                  ),
                ),

                // Search Results / Users List
                Expanded(
                  child: controller.isLoading
                      ? Center(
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
                        )
                      : controller.filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_search,
                                size: responsive.iconSize(64),
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: responsive.spacing16),
                              Padding(
                                padding: responsive.padding(horizontal: 32),
                                child: Text(
                                  controller.searchController.text.isEmpty
                                      ? 'No users found'
                                      : 'No results for "${controller.searchController.text}"',
                                  textAlign: TextAlign.center,
                                  style: responsive.textStyle(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: controller.filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = controller.filteredUsers[index];
                            return _buildAccountTile(responsive, user);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAccountTile(ResponsiveUtils responsive, UserModel user) {
    return ListTile(
      contentPadding: responsive.padding(
        horizontal: 16,
        vertical: responsive.responsiveValue(small: 8, medium: 10, large: 12),
      ),
      leading: CircularImage(
        heigth: responsive.responsiveValue(
          small: responsive.avatarSizeMedium,
          medium: responsive.avatarSizeMedium,
          large: responsive.avatarSizeLarge,
        ),
        widht: responsive.responsiveValue(
          small: responsive.avatarSizeMedium,
          medium: responsive.avatarSizeMedium,
          large: responsive.avatarSizeLarge,
        ),
        isNetworkImage: true,
        image: user.profilePic.isNotEmpty
            ? user.profilePic
            : TImages.profilePlaceholder,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              user.name,
              style: responsive.textStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      subtitle: Text(
        user.username,
        style: responsive.textStyle(fontSize: 14, color: Colors.grey[600]),
      ),
      onTap: () =>
          Get.to(() => ProfileScreen(username: user.username, userId: user.id)),
    );
  }
}
