import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/models/app_notification.dart';

class NotificationRepository {
  /// Mengambil daftar notifikasi dari Laravel API
  Future<List<AppNotification>> getNotifications(String userId, {bool isAdmin = false}) async {
    try {
      final endpoint = '/notifications?user_id=$userId&is_admin=$isAdmin';
      final response = await ApiService.get(endpoint);

      if (response['success'] == true && response['data'] is List) {
        final list = response['data'] as List;
        return list.map((item) => AppNotification.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('NotificationRepository.getNotifications error: $e');
      return [];
    }
  }

  /// Mengambil jumlah notifikasi belum dibaca dari Laravel API
  Future<int> getUnreadCount(String userId, {bool isAdmin = false}) async {
    try {
      final endpoint = '/notifications/unread-count?user_id=$userId&is_admin=$isAdmin';
      final response = await ApiService.get(endpoint);

      if (response['success'] == true) {
        return (response['unread_count'] as num?)?.toInt() ?? 0;
      }
      return 0;
    } catch (e) {
      debugPrint('NotificationRepository.getUnreadCount error: $e');
      return 0;
    }
  }

  /// Menandai satu notifikasi sebagai sudah dibaca di Laravel API
  Future<bool> markAsRead(String notificationId) async {
    try {
      final endpoint = '/notifications/$notificationId/read';
      final response = await ApiService.post(endpoint, {});

      return response['success'] == true;
    } catch (e) {
      debugPrint('NotificationRepository.markAsRead error: $e');
      return false;
    }
  }
}
