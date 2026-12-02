# notifications_interface

A pure Dart API for sending notification events. `Notifier()` returns a shared instance and its broadcast stream delivers each event to current subscribers. The sender and subscribers can live in separate packages.

A notification carries a level, text, and dismissibility. The base class uses all three fields and the concrete notification type for equality. Compatible with Dart 3 and Equatable 2.0.5 through 3.x.

See the [installation and usage example](../README.md).
