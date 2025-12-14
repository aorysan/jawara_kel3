import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/push_notification_service.dart';

class NotificationViewModel extends ChangeNotifier {
  final PushNotificationService _pushNotificationService =
      PushNotificationService();

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  final bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  NotificationViewModel() {
    _initializeListeners();
  }

  // Initialize listeners for notifications and unread count
  void _initializeListeners() {
    // Listen to notifications
    _pushNotificationService.getUserNotifications().listen((notifications) {
      _notifications = notifications;
      notifyListeners();
    });

    // Listen to unread count
    _pushNotificationService.getUnreadNotificationCount().listen((count) {
      _unreadCount = count;
      notifyListeners();
    });
  }

  // Mark single notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _pushNotificationService.markNotificationAsRead(notificationId);
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _pushNotificationService.markAllNotificationsAsRead();
    } catch (e) {
      debugPrint('Error marking all as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _pushNotificationService.deleteNotification(notificationId);
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  // Get notifications by type
  List<NotificationModel> getNotificationsByType(String type) {
    return _notifications.where((notif) => notif.type == type).toList();
  }

  // Get unread notifications
  List<NotificationModel> getUnreadNotifications() {
    return _notifications.where((notif) => !notif.isRead).toList();
  }
}
