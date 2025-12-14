import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/notification_model.dart';

class PushNotificationService {
  static final PushNotificationService _instance =
      PushNotificationService._internal();

  factory PushNotificationService() {
    return _instance;
  }

  PushNotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Initialize FCM
  Future<void> initializeFCM() async {
    try {
      // Request permission for iOS
      await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      // Get FCM token
      final String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _saveFCMTokenToFirestore(token);
      }

      // Handle token refresh
      _firebaseMessaging.onTokenRefresh.listen((newToken) {
        _saveFCMTokenToFirestore(newToken);
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _handleForegroundMessage(message);
      });

      // Handle notification when app is opened from background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _handleMessageOpenedApp(message);
      });

      debugPrint('FCM initialized successfully');
    } catch (e) {
      debugPrint('Error initializing FCM: $e');
    }
  }

  // Save FCM token to Firestore
  Future<void> _saveFCMTokenToFirestore(String token) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Error saving FCM token: $e');
    }
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Foreground message received:');
    debugPrint('Title: ${message.notification?.title}');
    debugPrint('Body: ${message.notification?.body}');
    // You can show a dialog or notification here
  }

  // Handle messages when app is opened from background
  void _handleMessageOpenedApp(RemoteMessage message) {
    debugPrint('Message opened from background:');
    debugPrint('Title: ${message.notification?.title}');
    // Navigate to relevant page based on message data
  }

  // Send notification to specific user when aktivitas is created
  Future<void> sendAktivitasNotification({
    required String title,
    required String body,
    required String aktivitasId,
    required String aktivitasType,
    required String targetUserId, // User who should receive notification
    required String senderName,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return;

      final notificationId = _firestore.collection('notifications').doc().id;

      final notificationData = NotificationModel(
        id: notificationId,
        title: title,
        body: body,
        type: 'aktivitas',
        relatedId: aktivitasId,
        senderId: user.uid,
        senderName: senderName,
        timestamp: DateTime.now(),
        data: {'aktivitasType': aktivitasType, 'targetUserId': targetUserId},
      );

      // Save to Firestore
      await _firestore
          .collection('users')
          .doc(targetUserId)
          .collection('notifications')
          .doc(notificationId)
          .set(notificationData.toMap());

      // Get FCM token of target user
      final targetUserDoc = await _firestore
          .collection('users')
          .doc(targetUserId)
          .get();
      final fcmToken = targetUserDoc.data()?['fcmToken'] as String?;

      if (fcmToken != null) {
        await _sendViaFCM(fcmToken, title, body, notificationData.data);
      }
    } catch (e) {
      debugPrint('Error sending aktivitas notification: $e');
    }
  }

  // Send notification to RT/RW for important activities
  Future<void> sendToRtRwNotification({
    required String title,
    required String body,
    required String aktivitasId,
    required String priority, // 'high', 'medium', 'low'
    required String senderName,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return;

      // Get all RT and RW users
      final rtRwUsers = await _firestore
          .collection('users')
          .where('role', whereIn: ['rt', 'rw'])
          .get();

      for (var rtRwDoc in rtRwUsers.docs) {
        final fcmToken = rtRwDoc.data()['fcmToken'] as String?;
        final userId = rtRwDoc.id;

        if (fcmToken != null) {
          final notificationId = _firestore
              .collection('notifications')
              .doc()
              .id;

          final notificationData = NotificationModel(
            id: notificationId,
            title: title,
            body: body,
            type: 'aktivitas',
            relatedId: aktivitasId,
            senderId: user.uid,
            senderName: senderName,
            timestamp: DateTime.now(),
            data: {'priority': priority, 'targetRole': 'rt_rw'},
          );

          // Save to Firestore
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('notifications')
              .doc(notificationId)
              .set(notificationData.toMap());

          // Send via FCM
          await _sendViaFCM(fcmToken, title, body, notificationData.data);
        }
      }
    } catch (e) {
      debugPrint('Error sending RT/RW notification: $e');
    }
  }

  // Send notification to all residents for important announcements
  Future<void> sendBroadcastNotification({
    required String title,
    required String body,
    required String aktivitasId,
    required String senderName,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return;

      // Get all users
      final allUsers = await _firestore.collection('users').get();

      for (var userDoc in allUsers.docs) {
        final fcmToken = userDoc.data()['fcmToken'] as String?;
        final userId = userDoc.id;

        if (fcmToken != null) {
          final notificationId = _firestore
              .collection('notifications')
              .doc()
              .id;

          final notificationData = NotificationModel(
            id: notificationId,
            title: title,
            body: body,
            type: 'aktivitas',
            relatedId: aktivitasId,
            senderId: user.uid,
            senderName: senderName,
            timestamp: DateTime.now(),
            data: {'broadcastType': 'announcement'},
          );

          // Save to Firestore
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('notifications')
              .doc(notificationId)
              .set(notificationData.toMap());

          // Send via FCM
          await _sendViaFCM(fcmToken, title, body, notificationData.data);
        }
      }
    } catch (e) {
      debugPrint('Error sending broadcast notification: $e');
    }
  }

  // Generic FCM sender
  Future<void> _sendViaFCM(
    String fcmToken,
    String title,
    String body,
    Map<String, dynamic> data,
  ) async {
    try {
      // This requires a backend service (Cloud Functions)
      // For now, you'll need to set this up in Firebase Cloud Functions
      // or use a backend API to send messages via FCM Admin SDK
      debugPrint('Notification sent to token: $fcmToken');
    } catch (e) {
      debugPrint('Error sending FCM message: $e');
    }
  }

  // Get notifications for current user
  Stream<List<NotificationModel>> getUserNotifications() {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllNotificationsAsRead() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return;

      final notifications = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();

      for (var doc in notifications.docs) {
        await doc.reference.update({'isRead': true});
      }
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(notificationId)
          .delete();
    } catch (e) {
      debugPrint('Error deleting notification: $e');
    }
  }

  // Get unread notification count
  Stream<int> getUnreadNotificationCount() {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return Stream.value(0);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
