// lib/data/models/chat_model.dart
class ChatModel {
  final String id;
  final String orderId;
  final String customerId;
  final String driverId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<MessageModel> messages;

  ChatModel({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.driverId,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['_id'] ?? json['id'],
      orderId: json['orderId'],
      customerId: json['customerId'],
      driverId: json['driverId'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      messages: (json['messages'] as List? ?? [])
          .map((message) => MessageModel.fromJson(message))
          .toList(),
    );
  }

  get unreadCount => null;

  get lastMessage => null;
}

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String orderId;
  final String type;
  final MessageContent content;
  final String status;
  final DateTime timestamp;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.orderId,
    required this.type,
    required this.content,
    required this.status,
    required this.timestamp,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? json['id'],
      chatId: json['chatId'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      orderId: json['orderId'],
      type: json['type'] ?? 'text',
      content: MessageContent.fromJson(json['content']),
      status: json['status'] ?? 'sent',
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class MessageContent {
  final String text;
  final String mediaUrl;
  final int duration;
  final int fileSize;
  final String fileName;

  MessageContent({
    required this.text,
    required this.mediaUrl,
    required this.duration,
    required this.fileSize,
    required this.fileName,
  });

  factory MessageContent.fromJson(Map<String, dynamic> json) {
    return MessageContent(
      text: json['text'] ?? '',
      mediaUrl: json['mediaUrl'] ?? '',
      duration: json['duration'] ?? 0,
      fileSize: json['fileSize'] ?? 0,
      fileName: json['fileName'] ?? '',
    );
  }
}