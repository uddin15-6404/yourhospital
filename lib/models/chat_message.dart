class ChatMessage {
  final int? id;
  final int chatId;
  final int senderId;
  final String content;
  final String type; // 'text', 'image', 'video', 'audio', 'file'
  final String? mediaPath;
  final DateTime timestamp;
  final bool isMe;
  final String? status; // 'sent', 'delivered', 'read'

  ChatMessage({
    this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.type = 'text',
    this.mediaPath,
    required this.timestamp,
    required this.isMe,
    this.status,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, int currentUserId) {
    final data = json['data'] != null ? json['data'] as Map<String, dynamic> : json;
    
    final sId = (data['sender_id'] as num).toInt();
    return ChatMessage(
      id: data['id'] as int?,
      chatId: (data['chat_id'] as num).toInt(),
      senderId: sId,
      content: data['message'] as String? ?? '',
      type: data['type'] as String? ?? 'text',
      mediaPath: data['media_path'] as String?,
      timestamp: data['created_at'] != null 
          ? DateTime.parse(data['created_at'] as String)
          : DateTime.now(),
      isMe: sId == currentUserId,
      status: data['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': 'chat_message',
      'chat_id': chatId,
      'sender_id': senderId,
      'message': content,
      'message_type': type,
      'media_path': mediaPath,
    };
  }
}

class Chat {
  final int id;
  final String type; // 'private', 'group'
  final int? createdBy;
  final DateTime createdAt;
  final GroupInfo? groupInfo;

  Chat({
    required this.id,
    required this.type,
    this.createdBy,
    required this.createdAt,
    this.groupInfo,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      createdBy: json['created_by'] != null ? (json['created_by'] as num).toInt() : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      groupInfo: json['group_info'] != null ? GroupInfo.fromJson(json['group_info']) : null,
    );
  }
}

class GroupInfo {
  final int chatId;
  final String name;
  final String? description;
  final String? avatar;

  GroupInfo({
    required this.chatId,
    required this.name,
    this.description,
    this.avatar,
  });

  factory GroupInfo.fromJson(Map<String, dynamic> json) {
    return GroupInfo(
      chatId: (json['chat_id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
      avatar: json['avatar'] as String?,
    );
  }
}
