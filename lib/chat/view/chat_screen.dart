import 'package:aartisau/chat/provider/chat_provider.dart';
import 'package:aartisau/chat/view/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/color.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String chatTitle;

  const ChatScreen({
    Key? key,
    required this.chatId,
    required this.chatTitle,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final Set<String> _readMessages = <String>{}; // Track read messages

  String? currentUserId;

  @override
  void initState() {
    super.initState();

    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    chatProvider.init().then((_) {
      currentUserId = chatProvider.currentUserId;
      chatProvider.fetchMessages(widget.chatId);
      chatProvider.joinChatRoom(widget.chatId);
      chatProvider.getUnreadCount(widget.chatId);
      chatProvider.addListener(_scrollToBottom);
    });

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        chatProvider.sendTyping(widget.chatId);
      } else {
        chatProvider.stopTyping(widget.chatId);
      }
    });
  }

  @override
  void dispose() {
    // final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    // chatProvider.leaveChatRoom(widget.chatId);
    // chatProvider.removeListener(_scrollToBottom);
    // _messageController.dispose();
    // _scrollController.dispose();
    // _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _sendMessage() {
    debugPrint("send message tapped");
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.sendMessage(widget.chatId, content);
    chatProvider.stopTyping(widget.chatId); // Stop typing after send

    _messageController.clear();
    _scrollToBottom();
  }

  void _markAsRead(String messageId) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.markMessageAsRead(messageId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chatTitle),
        backgroundColor: AartisauColors.buttonColor,
        foregroundColor: Colors.white,
        elevation: 1,
        actions: [
          Consumer<ChatProvider>(
            builder: (context, chatProvider, child) {
              return Container(
                margin: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    Icon(
                      chatProvider.isConnected
                          ? Icons.circle
                          : Icons.circle_outlined,
                      color:
                          chatProvider.isConnected ? Colors.green : Colors.red,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      chatProvider.isConnected ? 'Online' : 'Offline',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                if (chatProvider.messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'No messages yet. Start the conversation!',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: chatProvider.messages.length,
                  itemBuilder: (context, index) {
                    final message = chatProvider.messages[index];
                    final isMe = message.sender.id == currentUserId;

                    // Mark message as read if it's not from the current user and not already read
                    if (!isMe && !_readMessages.contains(message.id)) {
                      _readMessages.add(message.id);
                      _markAsRead(message.id);
                    }

                    return MessageBubble(
                      message: message,
                      isMe: isMe,
                      onTap: () => _markAsRead(message.id),
                    );
                  },
                );
              },
            ),
          ),

          // Input field
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, -2),
                  blurRadius: 4,
                  color: Colors.black.withOpacity(0.1),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _focusNode,
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Consumer<ChatProvider>(
                    builder: (context, chatProvider, child) {
                      return FloatingActionButton(
                        onPressed:
                            chatProvider.isConnected ? _sendMessage : null,
                        mini: true,
                        backgroundColor: chatProvider.isConnected
                            ? Theme.of(context).primaryColor
                            : Colors.grey,
                        child: const Icon(
                          Icons.send,
                          color: Colors.white,
                          size: 20,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
