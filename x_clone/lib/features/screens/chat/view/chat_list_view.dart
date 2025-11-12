import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/screens/chat/view/chat_screen.dart';
import 'package:x_clone/utils/helpers/time_stamp.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().fetchChatRooms();
    });
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';

    // Convert UTC to local time
    final localTime = time.toLocal();
    final now = DateTime.now();
    final difference = now.difference(localTime);

    if (difference.inDays == 0) {
      return DateFormat('HH:mm').format(localTime);
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE').format(localTime);
    } else {
      return DateFormat('dd/MM/yyyy').format(localTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages'), elevation: 0),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          if (chatProvider.isLoading && chatProvider.chatRooms.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.lightBlue),
              ),
            );
          }

          if (chatProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${chatProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => chatProvider.fetchChatRooms(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (chatProvider.chatRooms.isEmpty) {
            return const Center(child: Text('No conversations yet'));
          }

          return RefreshIndicator(
            backgroundColor: Colors.white,
            color: Colors.lightBlueAccent,
            onRefresh: () => chatProvider.fetchChatRooms(),
            child: ListView.builder(
              itemCount: chatProvider.chatRooms.length,
              itemBuilder: (context, index) {
                final room = chatProvider.chatRooms[index];

                return ListTile(
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundImage: room.user.profilePic != null
                        ? CachedNetworkImageProvider(room.user.profilePic!)
                        : null,
                    child: room.user.profilePic == null
                        ? Text(room.user.username[0].toUpperCase())
                        : null,
                  ),
                  title: Text(
                    room.user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    room.lastMessage!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: room.unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: room.unreadCount > 0
                          ? Colors.black
                          : Colors.grey[600],
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatTime(room.lastMessageTime),
                        style: TextStyle(
                          fontSize: 12,
                          color: room.unreadCount > 0
                              ? Theme.of(context).primaryColor
                              : Colors.grey,
                        ),
                      ),
                      if (room.unreadCount > 0) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            room.unreadCount > 9 ? '9+' : '${room.unreadCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          roomId: room.roomId,
                          otherUser: room.user,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
