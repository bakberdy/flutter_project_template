import 'package:client_notifications/src/features/notification_badge/domain/usecases/refresh_notification_badge_use_case.dart';
import 'package:client_notifications/src/features/notification_badge/presentation/blocs/notification_badge/notification_badge_bloc.dart';
import 'package:client_notifications/src/features/notification_badge/presentation/widgets/notification_badge_sync.dart';
import 'package:client_notifications/src/features/notification_badge/presentation/widgets/notifications_badge.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRefresh extends Mock implements RefreshNotificationBadgeUseCase {}

class _Probe extends StatefulWidget {
  const _Probe({super.key});

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The bloc is made outside the fake clock of the test.
Future<void> _settleBloc(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(pumpEventQueue);
  await tester.pump();
}

void main() {
  late _MockRefresh refresh;
  late NotificationBadgeBloc bloc;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    refresh = _MockRefresh();
    when(() => refresh(any())).thenAnswer((_) async => const Right(4));
    bloc = NotificationBadgeBloc(refresh);
    addTearDown(bloc.close);
  });

  Future<void> pumpSync(
    WidgetTester tester,
    String? userId, {
    Key probeKey = const ValueKey('probe'),
  }) => tester.pumpWidget(
    BlocProvider.value(
      value: bloc,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: NotificationBadgeSync(
          userId: userId,
          child: _Probe(key: probeKey),
        ),
      ),
    ),
  );

  void resume(WidgetTester tester) {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }

  testWidgets('a guest sends no request and clears nothing', (tester) async {
    bloc.add(const NotificationBadgeEvent.countRead(4));
    await pumpSync(tester, null);
    await tester.pump();
    resume(tester);
    await tester.pump();

    verifyNever(() => refresh(any()));
    expect(bloc.state.unread, 4);
  });

  testWidgets('a user at start refreshes once', (tester) async {
    await pumpSync(tester, 'user-1');
    await tester.pump();

    verify(() => refresh(any())).called(1);
  });

  testWidgets('returning to the foreground refreshes for a user', (
    tester,
  ) async {
    await pumpSync(tester, 'user-1');
    await tester.pump();
    clearInteractions(refresh);

    resume(tester);
    await tester.pump();

    verify(() => refresh(any())).called(1);
  });

  testWidgets('a changed user refreshes and keeps the child mounted', (
    tester,
  ) async {
    await pumpSync(tester, 'user-1');
    await tester.pump();
    final state = tester.state(find.byType(_Probe));
    clearInteractions(refresh);

    await pumpSync(tester, 'user-2');
    await tester.pump();

    verify(() => refresh(any())).called(1);
    expect(tester.state(find.byType(_Probe)), same(state));
  });

  testWidgets('the same user again refreshes nothing', (tester) async {
    await pumpSync(tester, 'user-1');
    await tester.pump();
    clearInteractions(refresh);

    await pumpSync(tester, 'user-1');
    await tester.pump();

    verifyNever(() => refresh(any()));
  });

  testWidgets('a guest who signs in refreshes', (tester) async {
    await pumpSync(tester, null);
    await tester.pump();

    await pumpSync(tester, 'user-1');
    await tester.pump();

    verify(() => refresh(any())).called(1);
  });

  testWidgets('sign-out clears the count, keeps the child and asks nothing', (
    tester,
  ) async {
    await pumpSync(tester, 'user-1');
    await tester.pump();
    final state = tester.state(find.byType(_Probe));
    clearInteractions(refresh);

    await pumpSync(tester, null);
    await tester.pump();

    expect(bloc.state.unread, 0);
    verifyNever(() => refresh(any()));
    expect(tester.state(find.byType(_Probe)), same(state));
  });

  testWidgets('sign-out may rebuild a listener outside the badge subtree', (
    tester,
  ) async {
    final userId = ValueNotifier<String?>('user-1');
    addTearDown(userId.dispose);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              NotificationsBadge(
                signedIn: true,
                builder: (context, badge) => Text('unread $badge'),
              ),
              ValueListenableBuilder(
                valueListenable: userId,
                builder: (context, id, _) =>
                    NotificationBadgeSync(userId: id, child: const _Probe()),
              ),
            ],
          ),
        ),
      ),
    );
    await _settleBloc(tester);
    expect(find.text('unread 4'), findsOneWidget);

    userId.value = null;
    await _settleBloc(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('unread 0'), findsOneWidget);
  });

  testWidgets('a guest has no badge', (tester) async {
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: NotificationsBadge(
            signedIn: false,
            builder: (context, badge) => Text('unread $badge'),
          ),
        ),
      ),
    );
    expect(find.text('unread null'), findsOneWidget);
  });
}
