import 'package:equatable/equatable.dart';

class NotificationModel extends Equatable {
  final int notificationId;
  final String? title;
  final String message;
  final String type; // ENUM: 'GENERAL', 'HEALTH_ALERT', 'APPOINTMENT', 'REMINDER', 'SYSTEM', 'OTHER'
  final String? contextType; // ENUM: 'DEVICE', 'APPOINTMENT', 'TEST', 'NONE'
  final String? contextId;
  final int recipientId;
  final int? senderId;
  final bool seen;
  final DateTime? scheduledAt;
  final String priority; // ENUM: 'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'
  final String targetApp; // ENUM: 'PATIENT_APP', 'DOCTOR_APP', 'BOTH'
  final String deliveryMethod; // ENUM: 'IN_APP', 'EMAIL', 'SMS', 'PUSH'
  final DateTime createdAt;
  final DateTime updatedAt;

  const NotificationModel({
    required this.notificationId,
    this.title,
    required this.message,
    required this.type,
    this.contextType,
    this.contextId,
    required this.recipientId,
    this.senderId,
    required this.seen,
    this.scheduledAt,
    required this.priority,
    required this.targetApp,
    required this.deliveryMethod,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      notificationId: json['notification_id'] as int,
      title: json['title'] as String?,
      message: json['message'] as String,
      type: json['type'] as String,
      contextType: json['context_type'] as String?,
      contextId: json['context_id'] as String?,
      recipientId: json['recipient_id'] as int,
      senderId: json['sender_id'] as int?,
      seen: json['seen'] as bool,
      scheduledAt: json['scheduled_at'] != null
          ? DateTime.parse(json['scheduled_at'] as String)
          : null,
      priority: json['priority'] as String,
      targetApp: json['target_app'] as String,
      deliveryMethod: json['delivery_method'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notification_id': notificationId,
      'title': title,
      'message': message,
      'type': type,
      'context_type': contextType,
      'context_id': contextId,
      'recipient_id': recipientId,
      'sender_id': senderId,
      'seen': seen,
      'scheduled_at': scheduledAt?.toIso8601String(),
      'priority': priority,
      'target_app': targetApp,
      'delivery_method': deliveryMethod,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Method to create a new instance with updated 'seen' status
  NotificationModel copyWith({
    bool? seen,
  }) {
    return NotificationModel(
      notificationId: notificationId,
      title: title,
      message: message,
      type: type,
      contextType: contextType,
      contextId: contextId,
      recipientId: recipientId,
      senderId: senderId,
      seen: seen ?? this.seen,
      scheduledAt: scheduledAt,
      priority: priority,
      targetApp: targetApp,
      deliveryMethod: deliveryMethod,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    notificationId,
    title,
    message,
    type,
    contextType,
    contextId,
    recipientId,
    senderId,
    seen,
    scheduledAt,
    priority,
    targetApp,
    deliveryMethod,
    createdAt,
    updatedAt,
  ];
}
