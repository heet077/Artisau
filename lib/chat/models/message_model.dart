class MessageModel {
  final String id;
  final String sender;
  final String chat;
  final String content;
  final String messageType;
  final List<String> readBy;
  final List<dynamic> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  MessageModel({
    required this.id,
    required this.sender,
    required this.chat,
    required this.content,
    required this.messageType,
    required this.readBy,
    required this.attachments,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'],
      sender: json['sender'],
      chat: json['chat'],
      content: json['content'],
      messageType: json['messageType'],
      readBy: List<String>.from(json['readBy']),
      attachments: json['attachments'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
