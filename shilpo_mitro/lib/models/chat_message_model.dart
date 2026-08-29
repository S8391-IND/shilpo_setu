class ChatMessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String conversationId;
  final String messageType; // 'text', 'voice', 'customOrder', 'priceOffer', 'image'
  final String content; // Original text message
  final String? translatedContent; // Auto-translated text into receiver's preferred language
  final String originalLanguage; // 'en', 'bn', 'hi', etc.
  final String targetLanguage; // 'bn', 'en', 'hi', etc.
  final String? mediaUrl;
  final Map<String, dynamic>? metadata;
  final String timestamp;
  final bool isRead;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.conversationId,
    required this.messageType,
    required this.content,
    this.translatedContent,
    this.originalLanguage = 'en',
    this.targetLanguage = 'bn',
    this.mediaUrl,
    this.metadata,
    this.timestamp = '10:30 AM',
    this.isRead = false,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'],
      senderId: json['senderId'],
      receiverId: json['receiverId'],
      conversationId: json['conversationId'],
      messageType: json['messageType'] ?? 'text',
      content: json['content'] ?? '',
      translatedContent: json['translatedContent'],
      originalLanguage: json['originalLanguage'] ?? 'en',
      targetLanguage: json['targetLanguage'] ?? 'bn',
      mediaUrl: json['mediaUrl'],
      metadata: json['metadata'],
      timestamp: json['timestamp'] ?? '10:30 AM',
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'conversationId': conversationId,
      'messageType': messageType,
      'content': content,
      'translatedContent': translatedContent,
      'originalLanguage': originalLanguage,
      'targetLanguage': targetLanguage,
      'mediaUrl': mediaUrl,
      'metadata': metadata,
      'timestamp': timestamp,
      'isRead': isRead,
    };
  }
}
