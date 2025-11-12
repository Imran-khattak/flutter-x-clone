// lib/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:x_clone/features/auth/controllers/auth_prodiver/auth_provider.dart';
import 'package:x_clone/features/controllers/chat/chat_controller.dart';
import 'package:x_clone/features/controllers/chat/message_controller.dart';
import 'package:x_clone/features/models/chat_model.dart';
import 'package:x_clone/features/models/user_model.dart';

class ChatScreen extends StatefulWidget {
  final String roomId;
  final UserModel otherUser;

  const ChatScreen({Key? key, required this.roomId, required this.otherUser})
    : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _currentUserId;

  @override
  void initState() {
    super.initState();

    // Get current user ID from auth provider
    _currentUserId = context.read<AuthProvider>().user?.id;

    // ✅ Use the MessageProvider from the Provider tree
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final messageProvider = context.read<MessageProvider>();
      final chatProvider = context.read<ChatProvider>();

      print('═══════════════════════════════════════════');
      print('📱 CHAT SCREEN INITIALIZED');
      print('═══════════════════════════════════════════');
      print('Room ID: ${widget.roomId}');
      print('Current User ID: $_currentUserId');
      print('Other User: ${widget.otherUser.username}');
      print('═══════════════════════════════════════════');

      // Join room
      chatProvider.socketService.joinRoom(widget.roomId);
      print('✅ Joined room: ${widget.roomId}');

      // Setup socket listeners
      messageProvider.setupSocketListeners(widget.roomId, _currentUserId ?? '');
      print('✅ Socket listeners setup');

      // Fetch messages
      messageProvider.fetchMessages(widget.roomId);
      print('✅ Fetching messages');

      // Mark as read
      chatProvider.markRoomAsRead(widget.roomId);
      print('✅ Marked as read');
    });

    // Scroll listener for pagination
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final messageProvider = context.read<MessageProvider>();
    if (_scrollController.position.pixels == 0 &&
        messageProvider.hasMore &&
        !messageProvider.isLoading) {
      messageProvider.fetchMessages(widget.roomId, loadMore: true);
    }
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    print('═══════════════════════════════════════════');
    print('📤 SENDING MESSAGE');
    print('═══════════════════════════════════════════');
    print('Room ID: ${widget.roomId}');
    print('Message: $message');
    print('═══════════════════════════════════════════');

    context.read<MessageProvider>().sendMessage(
      roomId: widget.roomId,
      message: message,
    );

    _messageController.clear();

    // Scroll to bottom after a short delay to allow message to be added
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    print('═══════════════════════════════════════════');
    print('🚪 LEAVING CHAT ROOM');
    print('═══════════════════════════════════════════');
    print('Room ID: ${widget.roomId}');
    print('═══════════════════════════════════════════');

    context.read<ChatProvider>().socketService.leaveRoom(widget.roomId);
    context.read<MessageProvider>().clearMessages();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: widget.otherUser.profilePic != null
                  ? CachedNetworkImageProvider(widget.otherUser.profilePic!)
                  : null,
              child: widget.otherUser.profilePic == null
                  ? Text(widget.otherUser.username[0].toUpperCase())
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUser.name,
                    style: const TextStyle(fontSize: 16),
                  ),
                  Consumer<MessageProvider>(
                    builder: (context, msgProvider, child) {
                      if (msgProvider.typingUserId != null) {
                        return const Text(
                          'typing...',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        );
                      }
                      return Text(
                        '@${widget.otherUser.username}',
                        style: const TextStyle(fontSize: 12),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<MessageProvider>(
              builder: (context, msgProvider, child) {
                if (msgProvider.isLoading && msgProvider.messages.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.lightBlue,
                      ),
                    ),
                  );
                }

                if (msgProvider.messages.isEmpty) {
                  return const Center(
                    child: Text('No messages yet. Start the conversation!'),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: msgProvider.messages.length,
                  itemBuilder: (context, index) {
                    final message = msgProvider.messages[index];
                    final isMe = message.sender.id == _currentUserId;
                    final showAvatar =
                        index == msgProvider.messages.length - 1 ||
                        msgProvider.messages[index + 1].sender.id !=
                            message.sender.id;

                    return _MessageBubble(
                      message: message,
                      isMe: isMe,
                      showAvatar: showAvatar,
                      onDelete: () => msgProvider.deleteMessage(message.id),
                    );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Start a new message',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                maxLines: 5,
                minLines: 1,
                onChanged: (value) {
                  // Send typing indicator
                  context.read<MessageProvider>().sendTypingIndicator(
                    widget.roomId,
                    _currentUserId ?? '',
                    value.isNotEmpty,
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Consumer<MessageProvider>(
              builder: (context, msgProvider, child) {
                return CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: IconButton(
                    icon: msgProvider.isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send, color: Colors.white),
                    onPressed: msgProvider.isSending ? null : _sendMessage,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Message Bubble Widget
class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final bool showAvatar;
  final VoidCallback onDelete;

  const _MessageBubble({
    Key? key,
    required this.message,
    required this.isMe,
    required this.showAvatar,
    required this.onDelete,
  }) : super(key: key);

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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe && showAvatar)
            CircleAvatar(
              radius: 16,
              backgroundImage: message.sender.profilePic != null
                  ? CachedNetworkImageProvider(message.sender.profilePic!)
                  : null,
              child: message.sender.profilePic == null
                  ? Text(message.sender.username[0].toUpperCase())
                  : null,
            )
          else if (!isMe)
            const SizedBox(width: 32),
          const SizedBox(width: 8),
          Flexible(
            child: GestureDetector(
              onLongPress: isMe
                  ? () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.delete),
                                title: const Text('Delete'),
                                onTap: () {
                                  Navigator.pop(context);
                                  onDelete();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isMe
                      ? Theme.of(context).primaryColor
                      : Colors.grey[300],
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(isMe ? 20 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.message,
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(message.createdAt),
                          style: TextStyle(
                            color: isMe
                                ? Colors.white.withOpacity(0.7)
                                : Colors.grey[600],
                            fontSize: 11,
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          Icon(
                            message.readBy.length > 1
                                ? Icons.done_all
                                : Icons.done,
                            size: 16,
                            color: message.readBy.length > 1
                                ? Colors.blue[200]
                                : Colors.white.withOpacity(0.7),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
