class ChatRoomModel {
  final int id;
  final String type;
  final String name;
  final int? offeringId;
  final String? lastMessage;
  final String? lastMessageAt;
  int unreadCount;
  final int memberCount;

  ChatRoomModel({
    required this.id,
    required this.type,
    required this.name,
    this.offeringId,
    this.lastMessage,
    this.lastMessageAt,
    required this.unreadCount,
    this.memberCount = 0,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    int parsedMemberCount = 0;

    // 1. Cek jika backend mengembalikan array/list anggota
    if (json['members'] is List) {
      parsedMemberCount = (json['members'] as List).length;
    } else if (json['users'] is List) {
      parsedMemberCount = (json['users'] as List).length;
    } else if (json['participants'] is List) {
      parsedMemberCount = (json['participants'] as List).length;
    } else {
      // 2. Cek jika backend mengembalikan field integer langsung
      parsedMemberCount = json['memberCount'] ??
          json['membersCount'] ??
          json['member_count'] ??
          json['members_count'] ??
          json['totalMembers'] ??
          json['total_members'] ??
          json['usersCount'] ??
          json['users_count'] ??
          0;
    }

    return ChatRoomModel(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      offeringId: json['offeringId'] ?? json['offering_id'],
      lastMessage: json['lastMessage'] ?? json['last_message'],
      lastMessageAt: json['lastMessageAt'] ?? json['last_message_at'],
      unreadCount: json['unreadCount'] ?? json['unread_count'] ?? 0,
      memberCount: parsedMemberCount,
    );
  }
}

class ChatMessageModel {
  final int id;
  final int roomId;
  final int senderId;
  final String senderName;
  final String content;
  final bool isEdited;
  final bool isDeleted;
  final String createdAt;

  ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    required this.content,
    this.isEdited = false,
    this.isDeleted = false,
    required this.createdAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] ?? 0,
      roomId: json['roomId'] ?? json['room_id'] ?? 0,
      senderId: json['senderId'] ?? json['sender_id'] ?? 0,
      senderName: json['senderName'] ?? json['sender_name'] ?? json['sender']?['name'] ?? 'Unknown',
      content: json['content'] ?? '',
      isEdited: json['isEdited'] ?? json['edited'] ?? false,
      isDeleted: json['isDeleted'] ?? json['deleted'] ?? false,
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
    );
  }
}