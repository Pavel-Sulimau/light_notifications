# light_notifications

Send notifications from Dart code and render them as Flutter banners. Use the interface alone in domain packages or install both packages in a Flutter app.

| Package | Runtime | Purpose |
| --- | --- | --- |
| [notifications_interface](notifications_interface/) | Dart 3 | Notification values and a shared broadcast notifier. Supports Equatable 2 and 3. |
| [notifications_implementation](notifications_implementation/) | Flutter 3.44 or later, Dart 3.12 or later | Animated banners, configurable placement, and optional swipe dismissal. |

## Install from Git

Add the packages you import to your app's pubspec. When importing both packages, replace both placeholders below with the same full commit SHA. Pub resolves the implementation’s sibling dependency to that exact commit, so a branch name or an omitted ref on the direct interface dependency can cause a source conflict.

```yaml
dependencies:
  notifications_interface:
    git:
      url: https://github.com/Pavel-Sulimau/light_notifications.git
      ref: <full-commit-sha>
      path: notifications_interface
  notifications_implementation:
    git:
      url: https://github.com/Pavel-Sulimau/light_notifications.git
      ref: <full-commit-sha>
      path: notifications_implementation
```

## Show a notification

Install one host for the app. A Material app can use its builder to wrap the navigator.

```dart
import 'package:material_ui/material_ui.dart' hide Notification;
import 'package:notifications_implementation/notifications_implementation.dart';
import 'package:notifications_interface/notifications_interface.dart';

final notifier = Notifier();

MaterialApp(
  builder: (context, child) => NotificationOverlay(
    notifier: notifier,
    child: child!,
  ),
  home: const HomePage(),
);
```

Once the host is mounted, send an event from any layer that imports the interface.

```dart
notifier.send(
  const Notification(level: NotificationLevel.info, text: 'Changes saved'),
);
```

The default banner appears at the bottom for five seconds. Override `notificationUIStrategy` to choose a widget, placement, and duration. A zero duration keeps a banner visible. A non-dismissible banner blocks interaction until it expires.
