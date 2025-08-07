import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/notification_model.dart';

class ContainerNotification extends StatelessWidget {
  final NotificationModel notification; // Required parameter
  final VoidCallback? onTap; // Optional callback for tap events

  const ContainerNotification({
    super.key,
    required this.notification, // Make notification required
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // Use the onTap callback
      child: Container(
        padding: const EdgeInsets.all(20), // Adjusted padding
        decoration: BoxDecoration(
          color: notification.seen
              ? Colors.grey.withOpacity(.1) // Slightly transparent if seen
              : Colors.blueGrey.withOpacity(0.2), // More prominent if unseen
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: notification.seen ? Colors.transparent : Colors.blueAccent.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Icon or Image based on notification type
            _buildNotificationIcon(notification.type),
            const SizedBox(width: 15),
            Expanded( // Use Expanded to ensure text wraps and takes available space
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title ?? _getDefaultTitle(notification.type), // Use title or default
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 18, // Slightly smaller for better fit
                      color: notification.seen ? Colors.white70 : Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification.message,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w400,
                      fontSize: 14, // Smaller font for message
                      color: notification.seen ? Colors.white54 : Colors.white70,
                    ),
                    maxLines: 2, // Allow message to span two lines
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (notification.scheduledAt != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Scheduled: ${notification.scheduledAt!.toLocal().toString().split(' ')[0]} ${notification.scheduledAt!.toLocal().hour}:${notification.scheduledAt!.toLocal().minute.toString().padLeft(2, '0')}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!notification.seen) // Show a dot if not seen
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(String type) {
    IconData iconData;
    Color iconColor;
    switch (type) {
      case 'HEALTH_ALERT':
        iconData = Icons.warning_rounded;
        iconColor = Colors.redAccent;
        break;
      case 'APPOINTMENT':
        iconData = Icons.calendar_today_rounded;
        iconColor = Colors.blueAccent;
        break;
      case 'REMINDER':
        iconData = Icons.alarm_on_rounded;
        iconColor = Colors.orangeAccent;
        break;
      case 'SYSTEM':
        iconData = Icons.settings_rounded;
        iconColor = Colors.grey;
        break;
      case 'OTHER':
        iconData = Icons.info_outline_rounded;
        iconColor = Colors.purpleAccent;
        break;
      case 'GENERAL':
      default:
        iconData = Icons.notifications_active_rounded;
        iconColor = Colors.greenAccent;
        break;
    }

    return Container(
      width: 45, // Icon container size
      height: 45,
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10), // Slightly rounded square
      ),
      child: Icon(iconData, color: iconColor, size: 28),
    );
  }

  String _getDefaultTitle(String type) {
    switch (type) {
      case 'HEALTH_ALERT':
        return 'Health Alert!';
      case 'APPOINTMENT':
        return 'New Appointment';
      case 'REMINDER':
        return 'Reminder';
      case 'SYSTEM':
        return 'System Notification';
      case 'GENERAL':
      default:
        return 'Notification';
    }
  }
}
