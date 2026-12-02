import 'dart:async';

import 'package:flutter/widgets.dart' hide Notification;
import 'package:notifications_interface/notifications_interface.dart';

import 'notification_ui_strategy.dart';

class NotificationOverlay extends StatefulWidget {
  const NotificationOverlay({
    super.key,
    required this.child,
    required this.notifier,
    this.notificationUIStrategy = defaultNotificationUIStrategy,
  });

  final Widget child;
  final Notifier notifier;
  final NotificationUIStrategy notificationUIStrategy;

  @override
  State<NotificationOverlay> createState() => _NotificationOverlayState();
}

class _NotificationOverlayState extends State<NotificationOverlay> {
  late StreamSubscription<Notification> _subscription;
  final _entries = <Notification, OverlayEntry>{};

  @override
  void initState() {
    super.initState();
    _subscription = widget.notifier.notifications.listen(_show);
  }

  @override
  void didUpdateWidget(NotificationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notifier != oldWidget.notifier) {
      _subscription.cancel();
      _subscription = widget.notifier.notifications.listen(_show);
    }
  }

  OverlayState? _findOverlay() {
    final ancestor = Overlay.maybeOf(context);
    if (ancestor != null) return ancestor;

    // Existing apps can install NotificationOverlay above MaterialApp or its Navigator.
    NavigatorState? navigator;
    void visit(Element element) {
      if (navigator != null) return;
      if (element is StatefulElement && element.state is NavigatorState) {
        navigator = element.state as NavigatorState;
      } else {
        element.visitChildren(visit);
      }
    }

    context.visitChildElements(visit);
    return navigator?.overlay;
  }

  void _show(Notification notification) {
    if (_entries.containsKey(notification)) return;
    final overlay = _findOverlay();
    if (overlay == null) {
      throw FlutterError(
        'NotificationOverlay requires a Navigator or Overlay.',
      );
    }

    final ui = widget.notificationUIStrategy(notification);
    final entry = OverlayEntry(
      builder: (_) => _Banner(
        notification: notification,
        ui: ui,
        onDismiss: () => _remove(notification),
      ),
    );
    _entries[notification] = entry;
    overlay.insert(entry);
  }

  void _remove(Notification notification) {
    _entries.remove(notification)
      ?..remove()
      ..dispose();
  }

  @override
  void dispose() {
    _subscription.cancel();
    for (final notification in _entries.keys.toList()) {
      _remove(notification);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Banner extends StatefulWidget {
  const _Banner({
    required this.notification,
    required this.ui,
    required this.onDismiss,
  });

  final Notification notification;
  final NotificationUI ui;
  final VoidCallback onDismiss;

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _animation.forward().whenComplete(() {
      final duration = widget.ui.settings.presenceTime;
      if (duration > Duration.zero) {
        _timer = Timer(duration, () {
          _animation.reverse().whenComplete(widget.onDismiss);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = widget.ui.settings.place == NotificationPlace.top;
    Widget banner = SafeArea(
      top: top,
      bottom: !top,
      child: Builder(builder: widget.ui.widgetBuilder),
    );
    if (widget.notification.dismissible) {
      banner = Dismissible(
        key: ValueKey(widget.notification),
        direction: top ? DismissDirection.up : DismissDirection.down,
        onDismissed: (_) => widget.onDismiss(),
        child: banner,
      );
    }
    return Stack(
      children: [
        if (!widget.notification.dismissible)
          const ModalBarrier(dismissible: false),
        Positioned(
          top: top ? 0 : null,
          bottom: top ? null : 0,
          left: 0,
          right: 0,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, top ? -1 : 1),
              end: Offset.zero,
            ).animate(_animation),
            child: banner,
          ),
        ),
      ],
    );
  }
}
