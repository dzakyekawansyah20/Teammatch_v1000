class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String message;
  final String type;
  final String category;
  final bool isRead;
  final String status;
  final DateTime createdAt;
  final String time;
  final Map<String, dynamic> data;
  final bool isAdmin;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.message,
    required this.type,
    required this.category,
    required this.isRead,
    required this.status,
    required this.createdAt,
    required this.time,
    this.data = const {},
    this.isAdmin = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    DateTime parsedTime;
    try {
      parsedTime = json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now();
    } catch (_) {
      parsedTime = DateTime.now();
    }

    return AppNotification(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Notifikasi',
      body: json['body']?.toString() ?? json['message']?.toString() ?? '',
      message: json['message']?.toString() ?? json['body']?.toString() ?? '',
      type: json['type']?.toString() ?? 'info',
      category: json['category']?.toString() ?? 'general',
      isRead: json['is_read'] == true || json['status'] == 'sudah_dibaca',
      status: json['status']?.toString() ?? 'belum_dibaca',
      createdAt: parsedTime,
      time: json['time']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : {},
      isAdmin: json['is_admin'] == true,
    );
  }

  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    String? message,
    String? type,
    String? category,
    bool? isRead,
    String? status,
    DateTime? createdAt,
    String? time,
    Map<String, dynamic>? data,
    bool? isAdmin,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      message: message ?? this.message,
      type: type ?? this.type,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      time: time ?? this.time,
      data: data ?? this.data,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }
}
