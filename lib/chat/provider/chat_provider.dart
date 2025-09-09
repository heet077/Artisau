import 'dart:convert';
import 'dart:developer';
import 'package:aartisau/chat/models/chat_list_model.dart';
import 'package:aartisau/chat/models/chat_message.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aartisau/core/services/url.dart';

class ChatProvider with ChangeNotifier {
  late IO.Socket _socket;
  String? _authToken;
  String? _userId;
  bool _isConnected = false;
  String? _currentUserId;
  String? get currentUserId => _currentUserId;
  final String _baseUrl = '$baseUrl/api/chats';

  List<ChatModel> _chats = [];
  List<ChatModel> get chats => _chats;

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  final Map<String, int> _unreadCounts = {};
  Map<String, int> get unreadCounts => _unreadCounts;

  bool get isConnected => _isConnected;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('access_token');
    _userId = prefs.getString('user_id');
    _currentUserId = _userId;

    if (_authToken == null || _userId == null) {
      debugPrint(
          "Auth token or user ID is null, cannot initialize ChatProvider");
      return;
    }
    // await fetchChats();
    debugPrint("ChatProvider initialized with user ID: $_userId");
    _initSocketConnection();
  }

  // Future<void> fetchChats() async {
  //   final response = await http.get(
  //     Uri.parse('$_baseUrl/$_userId'),
  //     headers: {
  //       'Authorization': 'Bearer $_authToken',
  //       'Content-Type': 'application/json',
  //     },
  //   );
  //   debugPrint("Fetch user chats response: ${response.body}");
  //   if (response.statusCode == 200) {
  //     final List<dynamic> chatList = jsonDecode(response.body)['data'];
  //     _chats = chatList.map((json) => ChatModel.fromJson(json)).toList();
  //     notifyListeners();
  //   }
  // }

  Future<bool> sendMessageHttp(String chatId, String content,
      {String messageType = 'text'}) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/messages/send'),
        headers: {
          'Authorization': 'Bearer $_authToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'chatId': chatId,
          'content': content,
          'userId': _userId,
          'messageType': messageType,
        }),
      );
      debugPrint("Send message URL: ${Uri.parse('$_baseUrl/messages/send')}");
      debugPrint("Send message request body: ${jsonEncode({
            'chatId': chatId,
            'content': content,
            'userId': _userId,
            'messageType': messageType,
          })}");
      debugPrint("Send message response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);

        // If the response contains the sent message, add it to local messages
        if (responseData['data'] != null) {
          final sentMessage = ChatMessage.fromJson(responseData['data']);
          // Check for duplicates before adding
          if (!_messages.any((msg) => msg.id == sentMessage.id)) {
            _messages.add(sentMessage);
            notifyListeners();
          }
        }

        return true;
      } else {
        debugPrint('Failed to send message: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Error sending message: $e');
      return false;
    }
  }

  Future<void> fetchMessages(String chatId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/$chatId/messages'),
      headers: {
        'Authorization': 'Bearer $_authToken',
        'Content-Type': 'application/json',
      },
    );
    debugPrint(
        "Fetch messages url: ${Uri.parse('$_baseUrl/$chatId/messages')}");
    debugPrint("Fetch messages response: ${response.body}");
    if (response.statusCode == 200 || response.statusCode == 201) {
      final List<dynamic> data = jsonDecode(response.body)['data'];
      _messages = data.map((json) => ChatMessage.fromJson(json)).toList();
      notifyListeners();
    }
  }

  void _initSocketConnection() {
    debugPrint("Initializing socket connection...");
    _socket = IO.io(
      "wss://api.mememotions.com",
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setExtraHeaders({
            'Authorization': 'Bearer $_authToken',
          })
          .build(),
    );

    _socket.connect();

    _socket.onConnect((_) {
      debugPrint("Socket connected");
      _isConnected = true;
      notifyListeners();
    });

    _socket.onDisconnect((_) {
      _isConnected = false;
      notifyListeners();
    });

    _socket.on('new_message', (data) {
      final newMsg = ChatMessage.fromJson(data['message']);
      // Check for duplicates before adding
      if (!_messages.any((msg) => msg.id == newMsg.id)) {
        _messages.add(newMsg);
        notifyListeners();
      }
    });

    _socket.on('message_sent', (data) {
      if (data['success'] == true && data['message'] != null) {
        final sentMsg = ChatMessage.fromJson(data['message']);
        // Check for duplicates before adding
        if (!_messages.any((msg) => msg.id == sentMsg.id)) {
          _messages.add(sentMsg);
          notifyListeners();
        }
      }
    });

    _socket.on('unread_count', (data) {
      final String chatId = data['chatId'];
      final int count = data['count'];
      _unreadCounts[chatId] = count;
      notifyListeners();
    });

    _socket.on('message_read', (data) {
      // Optionally handle message read confirmation
      log("Message marked as read: $data");
    });

    _socket.on('chat_read', (data) {
      if (data['success']) {
        final String chatId = data['chatId'];
        _unreadCounts[chatId] = 0;
        notifyListeners();
      }
    });

    _socket.on('error', (data) {
      debugPrint("Socket error: ${data['message']}");
    });
  }

  void joinChatRoom(String chatId) {
    if (_isConnected) {
      _socket.emit('join_chat', chatId);
    }
  }

  void leaveChatRoom(String chatId) {
    if (_isConnected) {
      _socket.emit('leave_chat', chatId);
    }
  }

  void sendMessage(String chatId, String content,
      {String messageType = 'text'}) {
    // Only use HTTP method to avoid duplicate messages
    sendMessageHttp(chatId, content, messageType: messageType);
    // Removed socket emission to prevent duplicate messages
    // The HTTP response already adds the message to the list
  }

  void markMessageAsRead(String messageId) {
    if (_isConnected) {
      _socket.emit('mark_as_read', {'messageId': messageId});
    }
  }

  void markChatAsRead(String chatId) {
    if (_isConnected) {
      _socket.emit('mark_chat_read', {'chatId': chatId});
    }
  }

  void getUnreadCount(String chatId) {
    if (_isConnected) {
      _socket.emit('get_unread_count', {'chatId': chatId});
    }
  }

  void sendTyping(String chatId) {
    if (_isConnected) {
      _socket.emit('typing', {'chatId': chatId});
    }
  }

  void stopTyping(String chatId) {
    if (_isConnected) {
      _socket.emit('stop_typing', {'chatId': chatId});
    }
  }

  @override
  void dispose() {
    _socket.dispose();
    super.dispose();
  }
}
