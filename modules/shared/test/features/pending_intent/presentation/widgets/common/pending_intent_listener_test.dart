import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/pending_intent/domain/entities/pending_resolution.dart';
import 'package:shared/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart';
import 'package:shared/src/features/pending_intent/presentation/blocs/pending_intent/pending_intent_bloc.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';

class _MockResolve extends Mock implements ResolvePendingIntentUseCase {}

User _user() => User(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

const _compose = PendingAction(type: 'compose');

void main() {
  usePackageAssets();

  late _MockResolve resolve;
  late ClientMainTab? requestedTab;
  late int nothingToResume;
  late List<PendingAction> runs;
  late bool runThrows;
  late GlobalKey<NavigatorState> navigatorKey;

  setUpAll(() {
    registerFallbackValue(
      ResolvePendingIntentParams(user: _user(), actionTypes: const {}),
    );
  });

  setUp(() async {
    resolve = _MockResolve();
    requestedTab = null;
    nothingToResume = 0;
    runs = [];
    runThrows = false;
    navigatorKey = GlobalKey<NavigatorState>();
    await GetIt.instance.reset();
    GetIt.instance.registerFactory<PendingIntentBloc>(
      () => PendingIntentBloc(resolve),
    );
  });

  tearDown(() => GetIt.instance.reset());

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
      ],
      supportedLocales: SharedLocalizations.supportedLocales,
      builder: (context, navigator) => PendingIntentListener(
        navigatorKey: navigatorKey,
        actionTypes: const {'compose'},
        actionLabel: (_, _) => 'writing a message',
        onRunAction: (_, action) async {
          runs.add(action);
          if (runThrows) throw StateError('failed');
        },
        onOpenTab: (tab) => requestedTab = tab,
        onNothingToResume: () {
          nothingToResume += 1;
          requestedTab = null;
        },
        builder: (_, _) => navigator ?? const SizedBox.shrink(),
      ),
      home: const Scaffold(body: SizedBox.shrink()),
    ),
  );

  PendingIntentListenerState listener(WidgetTester tester) => tester
      .state<PendingIntentListenerState>(find.byType(PendingIntentListener));

  Future<void> resume(WidgetTester tester) async {
    unawaited(listener(tester).resume(_user()));
    await tester.pumpAndSettle();
  }

  group('destinations', () {
    testWidgets('a tab is selected in the shell', (tester) async {
      await pumpHost(tester);
      resolveTo(
        const OpenPendingDestination(
          PendingDestination.tab(ClientMainTab.notifications),
        ),
      );

      await resume(tester);

      expect(requestedTab, ClientMainTab.notifications);
      expect(nothingToResume, 0);
    });

    testWidgets('nothing pending leaves no stale tab request', (
      tester,
    ) async {
      await pumpHost(tester);
      requestedTab = ClientMainTab.profile;
      resolveTo(const NoPendingResolution());

      await resume(tester);

      expect(requestedTab, isNull);
      expect(nothingToResume, 1);
    });

    testWidgets('an unreadable store does the same', (tester) async {
      await pumpHost(tester);
      when(() => resolve(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      await resume(tester);

      expect(requestedTab, isNull);
      expect(nothingToResume, 1);
    });
  });

  testWidgets('two resumes resolve once', (tester) async {
    await pumpHost(tester);
    final gate = Completer<Either<Failure, PendingResolution>>();
    when(() => resolve(any())).thenAnswer((_) => gate.future);

    final first = listener(tester).resume(_user());
    await listener(tester).resume(_user());
    gate.complete(const Right(NoPendingResolution()));
    await first;

    verify(() => resolve(any())).called(1);
  });

  group('actions', () {
    testWidgets('the prompt names the action and nothing runs before Confirm', (
      tester,
    ) async {
      await pumpHost(tester);
      resolveTo(const ConfirmPendingAction(_compose));

      await resume(tester);

      expect(find.text('Continue with writing a message?'), findsOneWidget);
      expect(runs, isEmpty);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(runs, [_compose]);
      expect(find.text('Continue with writing a message?'), findsNothing);
    });

    testWidgets('Cancel runs nothing', (tester) async {
      await pumpHost(tester);
      resolveTo(const ConfirmPendingAction(_compose));

      await resume(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(runs, isEmpty);
      expect(find.text('Continue with writing a message?'), findsNothing);
    });

    testWidgets('an action that throws shows an error Snackbar', (
      tester,
    ) async {
      await pumpHost(tester);
      runThrows = true;
      resolveTo(const ConfirmPendingAction(_compose));

      await resume(tester);
      await tester.tap(find.text('Continue'));
      // The Snackbar closes by itself, so the frames are stepped.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(runs, [_compose]);
      expect(
        find.text('Could not complete the action. Try again.'),
        findsOneWidget,
      );
    });
  });
}
