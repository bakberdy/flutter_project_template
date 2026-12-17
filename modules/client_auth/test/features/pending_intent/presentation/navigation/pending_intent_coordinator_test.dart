import 'dart:async';

import 'package:client_auth/gen/l10n/client_auth_localizations.dart';
import 'package:client_auth/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/clear_pending_intent_use_case.dart';
import 'package:client_auth/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart';
import 'package:client_auth/src/features/pending_intent/presentation/navigation/pending_intent_coordinator.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../design_system/test/support/package_assets.dart';

class _MockResolve extends Mock implements ResolvePendingIntentUseCase {}

class _MockClear extends Mock implements ClearPendingIntentUseCase {}

User _user({UserStatus status = UserStatus.active}) => User(
  id: 'user-1',
  email: 'user@example.com',
  role: UserRole.user,
  status: status,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

const _createEvent = PendingAction(type: PendingAction.createEventType);

void main() {
  usePackageAssets();

  late _MockResolve resolve;
  late _MockClear clear;
  late PendingActionRegistry handlers;
  late ClientMainTab? requestedTab;
  late GlobalKey<NavigatorState> navigatorKey;
  late PendingIntentCoordinator coordinator;

  setUpAll(() {
    registerFallbackValue(
      ResolvePendingIntentParams(
        user: _user(),
        handlers: PendingActionRegistry(),
      ),
    );
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    resolve = _MockResolve();
    clear = _MockClear();
    handlers = PendingActionRegistry();
    requestedTab = null;
    navigatorKey = GlobalKey<NavigatorState>();
    when(() => clear(any())).thenAnswer((_) async => const Right(unit));
    coordinator = PendingIntentCoordinator(
      resolveUseCase: resolve,
      clearUseCase: clear,
      handlers: handlers,
      selectTab: (tab) => requestedTab = tab,
      dropTab: () => requestedTab = null,
      context: () => navigatorKey.currentContext,
    );
  });

  void resolveTo(PendingResolution resolution) =>
      when(() => resolve(any())).thenAnswer((_) async => Right(resolution));

  Future<void> pumpHost(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      theme: DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
        SharedLocalizations.delegate,
        ClientAuthLocalizations.delegate,
      ],
      supportedLocales: ClientAuthLocalizations.supportedLocales,
      home: const Scaffold(body: SizedBox.shrink()),
    ),
  );

  group('destinations', () {
    test('a tab is selected in the shell', () async {
      resolveTo(
        const OpenPendingDestination(
          PendingDestination.tab(ClientMainTab.notifications),
        ),
      );

      await coordinator.resume(_user());

      expect(requestedTab, ClientMainTab.notifications);
    });

    test('a profile without a screen is dropped', () async {
      requestedTab = ClientMainTab.profile;
      resolveTo(
        const OpenPendingDestination(PendingDestination.profile('user-9')),
      );

      await coordinator.resume(_user());

      expect(requestedTab, isNull);
    });

    test('nothing pending does nothing', () async {
      resolveTo(const NoPendingResolution());

      await coordinator.resume(_user());

      expect(requestedTab, isNull);
    });

    test('an unreadable store does nothing', () async {
      when(() => resolve(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      await coordinator.resume(_user());

      expect(requestedTab, isNull);
    });
  });

  test('a user the use case refuses leaves no stale tab request', () async {
    requestedTab = ClientMainTab.profile;
    resolveTo(const NoPendingResolution());

    await coordinator.resume(_user());

    expect(requestedTab, isNull);
  });

  test('two resumes resolve once', () async {
    final gate = Completer<Either<Failure, PendingResolution>>();
    when(() => resolve(any())).thenAnswer((_) => gate.future);

    final first = coordinator.resume(_user());
    await coordinator.resume(_user());
    gate.complete(const Right(NoPendingResolution()));
    await first;

    verify(() => resolve(any())).called(1);
  });

  group('actions', () {
    late List<PendingAction> runs;

    void registerHandler({bool throws = false}) {
      runs = [];
      handlers.register(
        PendingAction.createEventType,
        PendingActionHandler(
          label: (_) => 'creating an event',
          run: (_, action) async {
            runs.add(action);
            if (throws) throw StateError('failed');
          },
        ),
      );
    }

    testWidgets('the prompt names the action and nothing runs before Confirm', (
      tester,
    ) async {
      await pumpHost(tester);
      registerHandler();
      resolveTo(const ConfirmPendingAction(_createEvent));

      unawaited(coordinator.resume(_user()));
      await tester.pumpAndSettle();

      expect(find.text('Continue with creating an event?'), findsOneWidget);
      expect(runs, isEmpty);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(runs, [_createEvent]);
      expect(find.text('Continue with creating an event?'), findsNothing);
    });

    testWidgets('Cancel runs nothing', (tester) async {
      await pumpHost(tester);
      registerHandler();
      resolveTo(const ConfirmPendingAction(_createEvent));

      unawaited(coordinator.resume(_user()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(runs, isEmpty);
      expect(find.text('Continue with creating an event?'), findsNothing);
    });

    testWidgets('a handler that throws shows an error Snackbar', (
      tester,
    ) async {
      await pumpHost(tester);
      registerHandler(throws: true);
      resolveTo(const ConfirmPendingAction(_createEvent));

      unawaited(coordinator.resume(_user()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      // The Snackbar closes by itself, so the frames are stepped.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(runs, [_createEvent]);
      expect(
        find.text('Could not complete the action. Try again.'),
        findsOneWidget,
      );
    });

    testWidgets('an action whose handler vanished shows no prompt', (
      tester,
    ) async {
      await pumpHost(tester);
      resolveTo(const ConfirmPendingAction(_createEvent));

      await coordinator.resume(_user());
      await tester.pumpAndSettle();

      expect(find.text('Continue'), findsNothing);
    });
  });

  test('clear forgets the pending intent and a waiting tab', () async {
    requestedTab = ClientMainTab.profile;

    await coordinator.clear();

    expect(requestedTab, isNull);

    verify(() => clear(any())).called(1);
  });
}
