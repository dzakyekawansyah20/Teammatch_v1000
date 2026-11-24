enum MessageStatus {
  sent,
  delivered,
  read;

  static MessageStatus fromString(String value) {
    return MessageStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => MessageStatus.sent,
    );
  }
}

class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final String body;
  final DateTime sentAt;
  final MessageStatus localStatus;

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    required this.sentAt,
    this.localStatus = MessageStatus.sent,
  });

  bool get isRead => localStatus == MessageStatus.read;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'body': body,
      'sent_at': sentAt.toIso8601String(),
      'local_status': localStatus.name,
      'dibaca': isRead,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    final isReadVal = json['dibaca'] == true ||
        json['is_read'] == true ||
        json['local_status'] == 'read';

    final sentAtStr = json['sent_at'] ?? json['waktu'];
    DateTime parsedSentAt;
    if (sentAtStr != null) {
      parsedSentAt =
          (DateTime.tryParse(sentAtStr.toString()) ?? DateTime.now()).toLocal();
    } else {
      parsedSentAt = DateTime.now();
    }

    final sid = (json['sender_id'] ?? json['pengirim_id'] ?? '').toString();
    final rid = (json['receiver_id'] ?? json['penerima_id'] ?? '').toString();

    String convId = (json['conversation_id'] ?? '').toString();
    if (convId.isEmpty && sid.isNotEmpty && rid.isNotEmpty) {
      final sInt = int.tryParse(sid);
      final rInt = int.tryParse(rid);
      if (sInt != null && rInt != null) {
        convId = sInt < rInt ? '$sInt-$rInt' : '$rInt-$sInt';
      } else {
        convId = '$sid-$rid';
      }
    }

    return Message(
      id: json['id'].toString(),
      conversationId: convId,
      senderId: sid,
      body: (json['body'] ?? json['pesan'] ?? '').toString(),
      sentAt: parsedSentAt,
      localStatus: isReadVal
          ? MessageStatus.read
          : MessageStatus.fromString(
              json['local_status']?.toString() ?? 'sent',
            ),
    );
  }

  factory Message.fromApiJson(
    Map<String, dynamic> json, {
    String? conversationId,
  }) {
    final isReadVal = json['dibaca'] == true || json['is_read'] == true;
    final sentAtStr = json['waktu'] ?? json['sent_at'];
    DateTime parsedSentAt;
    if (sentAtStr != null) {
      parsedSentAt =
          (DateTime.tryParse(sentAtStr.toString()) ?? DateTime.now()).toLocal();
    } else {
      parsedSentAt = DateTime.now();
    }

    final sid = (json['pengirim_id'] ?? json['sender_id'] ?? '').toString();
    final rid = (json['penerima_id'] ?? json['receiver_id'] ?? '').toString();

    String convId = conversationId ?? '';
    if (convId.isEmpty && sid.isNotEmpty && rid.isNotEmpty) {
      final sInt = int.tryParse(sid);
      final rInt = int.tryParse(rid);
      if (sInt != null && rInt != null) {
        convId = sInt < rInt ? '$sInt-$rInt' : '$rInt-$sInt';
      } else {
        convId = '$sid-$rid';
      }
    }

    return Message(
      id: json['id'].toString(),
      conversationId: convId,
      senderId: sid,
      body: (json['pesan'] ?? json['body'] ?? '').toString(),
      sentAt: parsedSentAt,
      localStatus: isReadVal ? MessageStatus.read : MessageStatus.sent,
    );
  }

  Message copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? body,
    DateTime? sentAt,
    MessageStatus? localStatus,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      body: body ?? this.body,
      sentAt: sentAt ?? this.sentAt,
      localStatus: localStatus ?? this.localStatus,
    );
  }
}
