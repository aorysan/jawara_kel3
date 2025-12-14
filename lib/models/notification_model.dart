class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // 'aktivitas', 'keuangan', 'warga', etc
  final String relatedId; // ID of related document
  final String senderId; // UID of who triggered the notification
  final String senderName; // Name of who triggered the notification
  final DateTime timestamp;
  final bool isRead;
  final Map<String, dynamic> data;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.relatedId,
    required this.senderId,
    required this.senderName,
    required this.timestamp,
    this.isRead = false,
    this.data = const {},
  });

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type,
      'relatedId': relatedId,
      'senderId': senderId,
      'senderName': senderName,
      'timestamp': timestamp,
      'isRead': isRead,
      'data': data,
    };
  }

  // Create from Firestore document
  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) {
    return NotificationModel(
      id: docId,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: map['type'] ?? 'aktivitas',
      relatedId: map['relatedId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? 'Unknown',
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] as dynamic).toDate()
          : DateTime.now(),
      isRead: map['isRead'] ?? false,
      data: map['data'] ?? {},
    );
  }

  // Copy with modifications
  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? type,
    String? relatedId,
    String? senderId,
    String? senderName,
    DateTime? timestamp,
    bool? isRead,
    Map<String, dynamic>? data,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      relatedId: relatedId ?? this.relatedId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
    );
  }
}
