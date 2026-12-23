import 'dart:async';

import 'package:client_notifications/src/features/notification_badge/domain/usecases/refresh_notification_badge_use_case.dart';
import 'package:client_notifications/src/features/notification_badge/presentation/blocs/notification_badge/notification_badge_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRefresh extends Mock implements RefreshNotificationBadgeUseCase {}

void main() {
  late _MockRefresh refresh;
  late NotificationBadgeBloc bloc;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    refresh = _MockRefresh();
    bloc = NotificationBadgeBloc(refresh);
    addTearDown(bloc.close);
  });

  test('a refresh reads the count', () async {
    when(() => refresh(any())).thenAnswer((_) async => const Right(4));

    bloc.add(const NotificationBadgeEvent.refreshRequested());
    await pumpEventQueue();

    expect(bloc.state.unread, 4);
  });

  test('a failed read keeps the last count', () async {
    when(() => refresh(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );

    bloc
      ..add(const NotificationBadgeEvent.countRead(3))
      ..add(const NotificationBadgeEvent.refreshRequested());
    await pumpEventQueue();

    expect(bloc.state.unread, 3);
  });

  for (final (name, event, unread) in [
    ('a newer count', const NotificationBadgeEvent.countRead(2), 2),
    ('a sign-out', const NotificationBadgeEvent.cleared(), 0),
  ]) {
    test('$name wins over a read that still runs', () async {
      final running = Completer<Either<Failure, int>>();
      when(() => refresh(any())).thenAnswer((_) => running.future);
      bloc
        ..add(const NotificationBadgeEvent.countRead(7))
        ..add(const NotificationBadgeEvent.refreshRequested());
      await pumpEventQueue();

      bloc.add(event);
      await pumpEventQueue();
      running.complete(const Right(9));
      await pumpEventQueue();

      expect(bloc.state.unread, unread);
    });
  }
}
