import 'package:material_ui/material_ui.dart' hide Notification;
import 'package:notifications_interface/notifications_interface.dart';

class PlainNotification extends StatelessWidget {
  const PlainNotification({super.key, required this.notification});

  final Notification notification;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          color: Colors.green,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [Text(notification.text)],
        ),
      ),
    );
  }
}
