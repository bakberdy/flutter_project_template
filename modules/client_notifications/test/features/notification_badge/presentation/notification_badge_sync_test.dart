import 'package:client_notifications/src/common/data/repositories/in_memory_notification_unread_repository.dart';
import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart';
import 'package:client_notifications/src/features/notification_badge/domain/usecases/refresh_notification_badge_use_case.dart';
import 'package:client_notifications/src/features/notification_badge/presentation/widgets/notification_badge_sync.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show Right;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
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

void main() {
  late _MockRefresh refresh;
  late InMemoryNotificationUnreadRepository tracker;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() async {
    refresh = _MockRefresh();
    tracker = InMemoryNotificationUnreadRepository()..setCount(4);
    when(() => refresh(any())).thenAnswer((_) async => const Right(4));
    await GetIt.instance.reset();
    GetIt.instance
      ..registerSingleton<RefreshNotificationBadgeUseCase>(refresh)
      ..registerSingleton<NotificationUnreadRepository>(tracker);
  });

  tearDown(() => GetIt.instance.reset());

  Future<void> pumpSync(
    WidgetTester tester,
    String? userId, {
    Key probeKey = const ValueKey('probe'),
  }) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: NotificationBadgeSync(
        userId: userId,
        child: _Probe(key: probeKey),
      ),
    ),
  );

  void resume(WidgetTester tester) {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }

  testWidgets('a guest sends no request and clears nothing', (tester) async {
    await pumpSync(tester, null);
    await tester.pump();
    resume(tester);
    await tester.pump();

    verifyNever(() => refresh(any()));
    expect(tracker.count, 4);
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

  testWidgets('sign-out clears the tracker, keeps the child and asks nothing', (
    tester,
  ) async {
    await pumpSync(tester, 'user-1');
    await tester.pump();
    final state = tester.state(find.byType(_Probe));
    clearInteractions(refresh);

    await pumpSync(tester, null);
    await tester.pump();

    expect(tracker.count, 0);
    verifyNever(() => refresh(any()));
    expect(tester.state(find.byType(_Probe)), same(state));
  });

  testWidgets('sign-out may rebuild a listener outside the badge subtree', (
    tester,
  ) async {
    final userId = ValueNotifier<String?>('user-1');
    addTearDown(userId.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            StreamBuilder<int>(
              stream: tracker.changes,
              initialData: tracker.count,
              builder: (context, _) => Text('unread ${tracker.count}'),
            ),
            ValueListenableBuilder(
              valueListenable: userId,
              builder: (context, id, _) =>
                  NotificationBadgeSync(userId: id, child: const _Probe()),
            ),
          ],
        ),
      ),
    );
    expect(find.text('unread 4'), findsOneWidget);

    userId.value = null;
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('unread 0'), findsOneWidget);
  });

  testWidgets('without the use case nothing happens and nothing throws', (
    tester,
  ) async {
    await GetIt.instance.reset();

    await pumpSync(tester, 'user-1');
    await tester.pump();
    resume(tester);
    await pumpSync(tester, 'user-2');
    await pumpSync(tester, null);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(_Probe), findsOneWidget);
  });
}
