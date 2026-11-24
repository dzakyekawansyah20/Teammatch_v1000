import 'message.dart';

class Conversation {
  final String id;
  final List<String> participantIds;
  final Message? lastMessage;
  final DateTime updatedAt;
  final bool isGroup;
  final String? groupName;
  final String? groupAvatar;
  final bool isPinned;
  final int unreadCount;
  final Map<String, dynamic>? partner;

  Conversation({
    required this.id,
    required this.participantIds,
    this.lastMessage,
    required this.updatedAt,
    this.isGroup = false,
    this.groupName,
    this.groupAvatar,
    this.isPinned = false,
    this.unreadCount = 0,
    this.partner,
  }) : assert(
         isGroup || participantIds.length == 2,
         'Percakapan privat TeamMatch harus tepat 2 peserta (chat privat 1-on-1)',
       );

  String getOtherParticipantId(String currentUserId) {
    return participantIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => participantIds.isNotEmpty ? participantIds.first : '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participant_ids': participantIds,
      'last_message': lastMessage?.toJson(),
      'updated_at': updatedAt.toIso8601String(),
      'is_group': isGroup,
      'group_name': groupName,
      'group_avatar': groupAvatar,
      'is_pinned': isPinned,
      'unread_count': unreadCount,
      if (partner != null) 'partner': partner,
    };
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final rawParticipants = json['participant_ids'] as List? ?? [];
    final participants = rawParticipants.map((e) => e.toString()).toList();

    DateTime parsedUpdatedAt;
    final rawUpdated = json['updated_at'];
    if (rawUpdated != null) {
      parsedUpdatedAt =
          (DateTime.tryParse(rawUpdated.toString()) ?? DateTime.now()).toLocal();
    } else {
      parsedUpdatedAt = DateTime.now();
    }

    Message? msg;
    if (json['last_message'] != null && json['last_message'] is Map) {
      msg = Message.fromJson(
        Map<String, dynamic>.from(json['last_message'] as Map),
      );
    }

    Map<String, dynamic>? partnerMap;
    if (json['partner'] != null && json['partner'] is Map) {
      partnerMap = Map<String, dynamic>.from(json['partner'] as Map);
    }

    return Conversation(
      id: json['id'].toString(),
      participantIds: participants,
      lastMessage: msg,
      updatedAt: parsedUpdatedAt,
      isGroup: json['is_group'] as bool? ?? false,
      groupName: json['group_name'] as String?,
      groupAvatar: json['group_avatar'] as String?,
      isPinned: json['is_pinned'] as bool? ?? false,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      partner: partnerMap,
    );
  }

  Conversation copyWith({
    String? id,
    List<String>? participantIds,
    Message? lastMessage,
    DateTime? updatedAt,
    bool? isGroup,
    String? groupName,
    String? groupAvatar,
    bool? isPinned,
    int? unreadCount,
    Map<String, dynamic>? partner,
  }) {
    return Conversation(
      id: id ?? this.id,
      participantIds: participantIds ?? this.participantIds,
      lastMessage: lastMessage ?? this.lastMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      isGroup: isGroup ?? this.isGroup,
      groupName: groupName ?? this.groupName,
      groupAvatar: groupAvatar ?? this.groupAvatar,
      isPinned: isPinned ?? this.isPinned,
      unreadCount: unreadCount ?? this.unreadCount,
      partner: partner ?? this.partner,
    );
  }
}
