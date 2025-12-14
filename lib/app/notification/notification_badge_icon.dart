import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/notification_viewmodel.dart';

class NotificationBadgeIcon extends StatelessWidget {
  final VoidCallback onPressed;
  final Color? color;
  final double iconSize;

  const NotificationBadgeIcon({
    super.key,
    required this.onPressed,
    this.color,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationViewModel>(
      builder: (context, viewModel, _) {
        return Stack(
          alignment: Alignment.topRight,
          children: [
            IconButton(
              icon: Icon(Icons.notifications, size: iconSize),
              color: color,
              onPressed: onPressed,
            ),
            if (viewModel.unreadCount > 0)
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                child: Text(
                  viewModel.unreadCount > 99
                      ? '99+'
                      : '${viewModel.unreadCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        );
      },
    );
  }
}
