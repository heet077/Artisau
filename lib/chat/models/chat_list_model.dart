import 'package:aartisau/chat/models/message_model.dart';

class ChatModel {
  final String id;
  final bool isGroupChat;
  final String chatName;
  final String userId;
  final List<String> adminIds;
  final String? productRequest;
  final String? estimate;
  final String? groupAdmin;
  final DateTime createdAt;
  final DateTime updatedAt;
  final MessageModel? latestMessage;
  final UserModel user;

  ChatModel({
    required this.id,
    required this.isGroupChat,
    required this.chatName,
    required this.userId,
    required this.adminIds,
    required this.productRequest,
    required this.estimate,
    required this.groupAdmin,
    required this.createdAt,
    required this.updatedAt,
    required this.latestMessage,
    required this.user,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['_id'],
      isGroupChat: json['isGroupChat'],
      chatName: json['chatName'],
      userId: json['userId'],
      adminIds: List<String>.from(json['adminIds']),
      productRequest: json['productRequest'],
      estimate: json['estimate'],
      groupAdmin: json['groupAdmin'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      latestMessage: json['latestMessage'] != null
          ? MessageModel.fromJson(json['latestMessage'])
          : null,
      user: UserModel.fromJson(json['user']),
    );
  }
}
class UserModel {
  final String id;
  final String name;
  final String mobile;
  final String email;

  UserModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      mobile: json['mobile'],
      email: json['email'],
    );
  }
}
