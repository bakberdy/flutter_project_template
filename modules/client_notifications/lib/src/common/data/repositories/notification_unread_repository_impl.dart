import 'dart:async';

import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:injectable/injectable.dart';

/// Holds the unread count in memory only: the center loads it again.
@LazySingleton(as: NotificationUnreadRepository)
class InMemoryNotificationUnreadRepository
    implements NotificationUnreadRepository {
  final _changes = StreamController<int>.broadcast();
  int _count = 0;

  @override
  int get count => _count;

  @override
  Stream<int> get changes => _changes.stream;

  @override
  void setCount(int count) {
    final next = count < 0 ? 0 : count;
    if (next == _count) return;
    _count = next;
    _changes.add(next);
  }

  @override
  void clear() => setCount(0);
}
