import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/repositories/notification_repository_impl.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotificationDataSource extends Mock
    implements NotificationDataSource {}

void main() {
  test('an unread count is never below zero', () async {
    final source = _MockNotificationDataSource();
    when(source.unreadCount).thenAnswer((_) async => -2);
    when(source.markAllRead).thenAnswer((_) async => -2);
    when(() => source.markRead('n1')).thenAnswer((_) async => -2);
    final repository = NotificationRepositoryImpl(source);

    expect(await repository.unreadCount(), const Right<Object, int>(0));
    expect(await repository.markAllRead(), const Right<Object, int>(0));
    expect(await repository.markRead('n1'), const Right<Object, int>(0));
  });
}
