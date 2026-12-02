import 'package:material_ui/material_ui.dart' hide Notification;
import 'package:flutter_test/flutter_test.dart';
import 'package:notifications_implementation/notifications_implementation.dart';
import 'package:notifications_interface/notifications_interface.dart';

const message = Notification(level: NotificationLevel.info, text: 'Saved');

Future<void> show(WidgetTester tester, Notification notification) async {
  Notifier().send(notification);
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'wrapper shows one default banner per equal notification and expires it',
    (tester) async {
      await tester.pumpWidget(
        NotificationOverlay(
          notifier: Notifier(),
          child: const MaterialApp(home: Scaffold()),
        ),
      );
      await show(tester, message);
      await show(tester, message);
      expect(find.text('Saved'), findsOneWidget);
      expect(tester.getCenter(find.text('Saved')).dy, greaterThan(300));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
      await show(tester, message);
      expect(find.text('Saved'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('route host supports custom top placement and swipe dismissal', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationOverlay(
          notifier: Notifier(),
          notificationUIStrategy: (event) => NotificationUI(
            (_) => Material(child: Text(event.text)),
            const NotificationSettings(
              place: NotificationPlace.top,
              presenceTime: Duration.zero,
            ),
          ),
          child: const Scaffold(),
        ),
      ),
    );
    await show(tester, message);
    expect(tester.getCenter(find.text('Saved')).dy, lessThan(300));
    await tester.pump(const Duration(seconds: 30));
    await tester.fling(find.text('Saved'), const Offset(0, -100), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('a non-dismissible notification blocks input until expiry', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) =>
            NotificationOverlay(notifier: Notifier(), child: child!),
        home: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Tap'),
            ),
          ),
        ),
      ),
    );
    await show(
      tester,
      const Notification(
        level: NotificationLevel.error,
        text: 'Busy',
        dismissible: false,
      ),
    );
    await tester.tapAt(tester.getCenter(find.text('Tap')));
    expect(taps, 0);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tap'));
    expect(taps, 1);
  });
}
