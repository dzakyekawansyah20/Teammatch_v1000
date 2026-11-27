import 'package:flutter/foundation.dart';
import '../../domain/models/app_notification.dart';
import '../../data/repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository;

  NotificationProvider({NotificationRepository? repository})
      : _repository = repository ?? NotificationRepository();

  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Memuat notifikasi dan hitung jumlah belum dibaca
  Future<void> fetchNotifications(String userId, {bool isAdmin = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await _repository.getNotifications(userId, isAdmin: isAdmin);
      _notifications = results;
      _unreadCount = _notifications.where((n) => !n.isRead).length;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui jumlah unread badge secara efisien
  Future<void> refreshUnreadCount(String userId, {bool isAdmin = false}) async {
    try {
      final count = await _repository.getUnreadCount(userId, isAdmin: isAdmin);
      if (_unreadCount != count) {
        _unreadCount = count;
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Menandai SATU notifikasi sebagai sudah dibaca
  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      // Optimistic update
      _notifications[index] = _notifications[index].copyWith(
        isRead: true,
        status: 'sudah_dibaca',
      );
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      notifyListeners();

      await _repository.markAsRead(notificationId);
    }
  }
}
