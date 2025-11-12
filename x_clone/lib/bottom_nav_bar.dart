import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:x_clone/features/screens/chat/view/chat_list_view.dart';
import 'package:x_clone/features/screens/home/view/home_screen.dart';
import 'package:x_clone/features/screens/notifications/view/notifications_screen.dart';
import 'package:x_clone/features/screens/search_screen/search_screen.dart';

class NavigationProvider extends ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void updateIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  final pages = [
    const HomeScreen(),
    SearchScreen(),
    const NotificationsScreen(),
    ChatListScreen(),
  ];
}

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationProvider>(
      builder: (context, navigationProvider, child) {
        return Scaffold(
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: navigationProvider.selectedIndex,
            onTap: (index) => navigationProvider.updateIndex(index),
            backgroundColor: Colors.white,
            selectedItemColor: Colors.black,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            items: const [
              BottomNavigationBarItem(icon: Icon(Iconsax.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.search_normal),
                label: 'Search',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.notification),
                label: 'Notifications',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.mail),
                label: 'Messages',
              ),
            ],
          ),
          body: Consumer<NavigationProvider>(
            builder: (context, controller, _) =>
                controller.pages[controller.selectedIndex],
          ),
        );
      },
    );
  }
}
