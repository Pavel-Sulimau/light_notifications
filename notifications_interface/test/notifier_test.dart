import 'package:notifications_interface/notifications_interface.dart';
import 'package:test/test.dart';

class _Special extends Notification {
  const _Special(String text)
      : super(text: text, level: NotificationLevel.info);
}

void main() {
  test('equality uses the notification type, level, text and dismissibility',
      () {
    Notification info(String text) =>
        Notification(text: text, level: NotificationLevel.info);
    final first = info('hello');
    final second = info('hello');
    expect(identical(first, second), isFalse);
    expect(first, second);
    expect(first.hashCode, second.hashCode);
    expect(first, isNot(const _Special('hello')));
    expect(first, isNot(info('other')));
    expect(
        first,
        isNot(
            const Notification(text: 'hello', level: NotificationLevel.error)));
    expect(
        first,
        isNot(const Notification(
            text: 'hello', level: NotificationLevel.info, dismissible: false)));
  });

  test('all subscribers receive events sent through the shared notifier',
      () async {
    const message = Notification(text: 'hello', level: NotificationLevel.info);
    final deliveries = Future.wait(
        [Notifier().notifications.first, Notifier().notifications.first]);
    Notifier().send(message);
    expect(await deliveries, [message, message]);
  });
}
