class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final String status;
  final String priority;
  final Map<String, dynamic> data;
  final List<String> fcmTokens;
  final List<DeliveryResult> deliveryResults;
  final DateTime? scheduledFor;
  final DateTime? readAt;
  final DateTime? clickedAt;
  final int retryCount;
  final Metadata metadata;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.status,
    required this.priority,
    required this.data,
    required this.fcmTokens,
    required this.deliveryResults,
    this.scheduledFor,
    this.readAt,
    this.clickedAt,
    required this.retryCount,
    required this.metadata,
    required this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      data: Map<String, dynamic>.from(json['data'] ?? {}),
      fcmTokens: List<String>.from(json['fcmTokens'] ?? []),
      deliveryResults: (json['deliveryResults'] as List? ?? [])
          .map((e) => DeliveryResult.fromJson(e))
          .toList(),
      scheduledFor: json['scheduledFor'] != null
          ? DateTime.tryParse(json['scheduledFor'])
          : null,
      readAt:
          json['readAt'] != null ? DateTime.tryParse(json['readAt']) : null,
      clickedAt: json['clickedAt'] != null
          ? DateTime.tryParse(json['clickedAt'])
          : null,
      retryCount: json['retryCount'] ?? 0,
      metadata: Metadata.fromJson(json['metadata'] ?? {}),
      expiresAt: DateTime.parse(json['expiresAt']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

class DeliveryResult {
  final String? token;
  final bool success;
  final String error;
  final String? messageId;
  final DateTime timestamp;

  DeliveryResult({
    this.token,
    required this.success,
    required this.error,
    this.messageId,
    required this.timestamp,
  });

  factory DeliveryResult.fromJson(Map<String, dynamic> json) {
    return DeliveryResult(
      token: json['token'],
      success: json['success'] ?? false,
      error: json['error'] ?? '',
      messageId: json['messageId'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class Metadata {
  final String source;
  final List<String> tags;
  final String? campaign;

  Metadata({
    required this.source,
    required this.tags,
    this.campaign,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) {
    return Metadata(
      source: json['source'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      campaign: json['campaign'],
    );
  }
}
