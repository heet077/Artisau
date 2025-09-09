class ChatMessage {
  final String id;
  final String chatId;
  final String content;
  final String messageType;
  final List<dynamic> attachments;
  final List<String> readBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Sender sender;

  ChatMessage({
    required this.id,
    required this.chatId,
    required this.content,
    required this.messageType,
    required this.attachments,
    required this.readBy,
    required this.createdAt,
    required this.updatedAt,
    required this.sender,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['_id'],
      chatId: json['chat'],
      content: json['content'],
      messageType: json['messageType'],
      attachments: json['attachments'] ?? [],
      readBy: List<String>.from(json['readBy'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      sender: Sender.fromJson(json['sender']),
    );
  }
}

class Sender {
  final String id;
  final String name;
  final String role;

  Sender({
    required this.id,
    required this.name,
    required this.role,
  });

  factory Sender.fromJson(Map<String, dynamic> json) {
    return Sender(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      role: json['role'],
    );
  }
}
