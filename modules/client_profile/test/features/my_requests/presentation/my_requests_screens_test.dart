import 'dart:async';

import 'package:auto_route/auto_route.dart';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_action_refs.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_detail.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/cancel_request_use_case.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/download_request_export_use_case.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/my_requests/my_requests_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_action/request_action_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/request_detail/request_detail_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/requests_summary/requests_summary_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/screens/my_requests_screen.dart';
import 'package:client_profile/src/features/my_requests/presentation/screens/request_detail_screen.dart';
import 'package:client_profile/src/features/my_requests/presentation/widgets/my_requests_row.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/package_assets.dart';
import '../support/request_fixtures.dart';

class _MockStackRouter extends Mock implements StackRouter {}

class _MockListBloc extends Mock implements MyRequestsBloc {}

class _MockDetailBloc extends Mock implements RequestDetailBloc {}

class _MockSummaryBloc extends Mock implements RequestsSummaryBloc {}

class _MockCancel extends Mock implements CancelRequestUseCase {}

class _MockDownload extends Mock implements DownloadRequestExportUseCase {}

Widget _app({
  required Widget child,
  String locale = 'en',
  List<RepositoryProvider<dynamic>> providers = const [],
}) => MaterialApp(
  locale: Locale(locale),
  theme: DsTheme.light(),
  localizationsDelegates: const [
    ...GlobalMaterialLocalizations.delegates,
    ClientProfileLocalizations.delegate,
    DesignSystemLocalizations.delegate,
    SharedLocalizations.delegate,
  ],
  supportedLocales: ClientProfileLocalizations.supportedLocales,
  home: providers.isEmpty
      ? child
      : MultiRepositoryProvider(providers: providers, child: child),
);

void main() {
  usePackageAssets();

  setUpAll(() {
    registerFallbackValue(const MyRequestsEvent.started());
    registerFallbackValue(const RequestDetailEvent.started());
  });

  group('MyRequestsScreen', () {
    late _MockListBloc bloc;
    late _MockStackRouter router;

    setUp(() {
      bloc = _MockListBloc();
      router = _MockStackRouter();
      when(
        () => router.pushPath<Object?>(any()),
      ).thenAnswer((_) async => null);
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => bloc.add(any())).thenReturn(null);
      when(() => bloc.isClosed).thenReturn(false);
      when(bloc.close).thenAnswer((_) async {});
    });

    Future<void> pump(
      WidgetTester tester,
      MyRequestsState state, {
      String locale = 'en',
    }) async {
      when(() => bloc.state).thenReturn(state);
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          locale: locale,
          child: StackRouterScope(
            controller: router,
            stateHash: 0,
            child: BlocProvider<MyRequestsBloc>.value(
              value: bloc,
              child: const MyRequestsScreen(),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('lists the requests with type, subject, date and status', (
      tester,
    ) async {
      await pump(
        tester,
        MyRequestsState(
          status: const StateStatus.success(),
          lists: {
            RequestGroupFilter.active: [
              item('a'),
              item(
                'b',
                type: 'export',
                statusDetail: 'preparing',
                subject: 'Account',
              ),
            ],
          },
        ),
      );

      expect(find.text('Join request'), findsOneWidget);
      expect(find.text('Data export'), findsOneWidget);
      expect(find.textContaining('Hike to Kok Zhailau'), findsOneWidget);
      expect(find.text('Waiting for the organizer'), findsOneWidget);
      expect(find.text('Preparing'), findsOneWidget);
    });

    testWidgets('a type or state the client does not know reads generically', (
      tester,
    ) async {
      await pump(
        tester,
        MyRequestsState(
          status: const StateStatus.success(),
          lists: {
            RequestGroupFilter.active: [
              item('x', type: 'deletion_progress', statusDetail: 'in_progress'),
            ],
          },
        ),
      );

      expect(find.text('Request'), findsOneWidget);
      expect(find.text('Updated'), findsOneWidget);
    });

    testWidgets('the chips switch the list', (tester) async {
      await pump(
        tester,
        MyRequestsState(
          status: const StateStatus.success(),
          lists: {
            RequestGroupFilter.active: [item('a')],
          },
        ),
      );

      await tester.tap(find.text('Completed'));
      await tester.pump();

      expect(
        verify(() => bloc.add(captureAny())).captured.single,
        const MyRequestsEvent.groupChanged(RequestGroupFilter.completed),
      );
    });

    testWidgets('a tap opens that request through its contract', (
      tester,
    ) async {
      await pump(
        tester,
        MyRequestsState(
          status: const StateStatus.success(),
          lists: {
            RequestGroupFilter.active: [item('req-7')],
          },
        ),
      );

      await tester.tap(find.text('Join request'));
      await tester.pump();

      verify(
        () => router.pushPath<Object?>(
          ClientProfilePaths.requestDetailOf('req-7'),
        ),
      ).called(1);
    });

    testWidgets('coming back from a request reloads the list (C-07)', (
      tester,
    ) async {
      await pump(
        tester,
        MyRequestsState(
          status: const StateStatus.success(),
          lists: {
            RequestGroupFilter.active: [item('req-7')],
          },
        ),
      );

      await tester.tap(find.text('Join request'));
      await tester.pump();

      verify(() => bloc.add(const MyRequestsEvent.started())).called(1);
    });

    testWidgets('a report row names its target and category', (tester) async {
      await pump(
        tester,
        MyRequestsState(
          status: const StateStatus.success(),
          lists: {
            RequestGroupFilter.active: [
              item(
                'rep',
                type: 'report',
                subject: 'KZ-2026-000123',
                targetType: 'message',
                categoryLabel: 'Spam',
              ),
              item('join'),
            ],
          },
        ),
      );

      expect(find.textContaining('Message · Spam'), findsOneWidget);
    });

    testWidgets('no requests: the empty state explains what appears (A17)', (
      tester,
    ) async {
      await pump(
        tester,
        const MyRequestsState(
          status: StateStatus.success(),
          lists: {RequestGroupFilter.active: []},
        ),
      );

      expect(find.text('No active requests'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DsAnswerPage),
          matching: find.textContaining('data exports'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a failed reload keeps the list and notes the connection', (
      tester,
    ) async {
      await pump(
        tester,
        MyRequestsState(
          status: const StateStatus.error(NoConnectionFailure(source: 't')),
          lists: {
            RequestGroupFilter.active: [item('a')],
          },
        ),
      );

      expect(find.text('Join request'), findsOneWidget);
      expect(
        find.text('No connection. Showing the last loaded list.'),
        findsOneWidget,
      );
    });

    testWidgets('a first load that fails offers Retry', (tester) async {
      await pump(
        tester,
        const MyRequestsState(
          status: StateStatus.error(NoConnectionFailure(source: 't')),
        ),
      );

      expect(find.text('No connection'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(
        verify(() => bloc.add(captureAny())).captured.single,
        const MyRequestsEvent.started(),
      );
    });

    testWidgets('a retry keeps the error on screen with Retry loading', (
      tester,
    ) async {
      await pump(
        tester,
        const MyRequestsState(
          status: StateStatus.loading(),
          failure: NoConnectionFailure(source: 't'),
        ),
      );

      expect(find.text('No connection'), findsOneWidget);
      final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
      expect(page.primaryActionLoading, isTrue);
    });

    testWidgets('ru and kk are complete', (tester) async {
      for (final (locale, title) in [
        ('ru', 'Мои заявки'),
        ('kk', 'Менің сұраныстарым'),
      ]) {
        await pump(
          tester,
          const MyRequestsState(
            status: StateStatus.success(),
            lists: {RequestGroupFilter.active: []},
          ),
          locale: locale,
        );
        expect(find.text(title), findsOneWidget);
      }
    });
  });

  group('MyRequestsRow', () {
    testWidgets('shows the number of active requests, none for zero', (
      tester,
    ) async {
      final bloc = _MockSummaryBloc();
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(bloc.close).thenAnswer((_) async {});
      var taps = 0;
      Future<void> pump(RequestsSummaryState state) async {
        when(() => bloc.state).thenReturn(state);
        // A fresh tree: the mocked bloc does not emit.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _app(
            child: Scaffold(
              body: BlocProvider<RequestsSummaryBloc>.value(
                value: bloc,
                child: MyRequestsRow(onTap: () => taps++),
              ),
            ),
          ),
        );
        await tester.pump();
      }

      await pump(const RequestsSummaryState(activeCount: 3));
      expect(find.text('My requests'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.text('My requests'));
      expect(taps, 1);

      await pump(const RequestsSummaryState(activeCount: 0));
      expect(find.text('0'), findsNothing);
      await pump(const RequestsSummaryState());
      expect(find.text('3'), findsNothing);
    });
  });

  group('RequestDetailScreen', () {
    late _MockDetailBloc bloc;
    late _MockCancel cancel;
    late _MockDownload download;

    setUp(() {
      cancel = _MockCancel();
      download = _MockDownload();
      bloc = _MockDetailBloc();
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      when(() => bloc.add(any())).thenReturn(null);
      when(bloc.close).thenAnswer((_) async {});
    });

    Future<void> pump(
      WidgetTester tester,
      RequestDetailState state,
    ) async {
      when(() => bloc.state).thenReturn(state);
      tester.view.physicalSize = const Size(600, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          child: MultiBlocProvider(
            providers: [
              BlocProvider<RequestDetailBloc>.value(value: bloc),
              BlocProvider<RequestActionBloc>(
                create: (_) => RequestActionBloc(cancel, download),
              ),
            ],
            child: const RequestDetailScreen(requestId: 'r-1'),
          ),
        ),
      );
      await tester.pump();
    }

    RequestDetailState loaded(RequestDetail detail) => RequestDetailState(
      status: const StateStatus.success(),
      detail: detail,
    );

    testWidgets('shows the timeline with dates, notes and the reason', (
      tester,
    ) async {
      await pump(
        tester,
        loaded(detail(reason: 'It broke the rule.')),
      );

      expect(find.text('Data export'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Preparing'), findsOneWidget);
      expect(find.text('The file is ready'), findsOneWidget);
      expect(find.text('Reason'), findsOneWidget);
      expect(find.text('It broke the rule.'), findsOneWidget);
    });

    testWidgets('a reporter sees only the outcome about another sanction', (
      tester,
    ) async {
      await pump(
        tester,
        loaded(detail(type: 'report', replyOutcome: 'no_violation_found')),
      );

      expect(find.text('No violation was found.'), findsOneWidget);
    });

    testWidgets('an action kind the client does not know is not shown', (
      tester,
    ) async {
      await pump(
        tester,
        loaded(
          detail(actions: [const RequestActionOffer(kind: 'withdraw')]),
        ),
      );

      expect(find.byType(DsButton), findsNothing);
    });

    testWidgets('Download runs its use case with the export and reloads the '
        'request when it changed', (tester) async {
      when(() => download(any())).thenAnswer((_) async => const Right(true));
      await pump(
        tester,
        loaded(
          detail(
            actions: [
              RequestActionOffer(
                kind: 'download_export',
                availableUntil: DateTime.utc(2026, 11, 28),
              ),
            ],
          ),
        ),
      );

      expect(find.textContaining('Available until'), findsOneWidget);
      await tester.tap(find.widgetWithText(DsButton, 'Download'));
      await tester.pump();
      await tester.pump();

      verify(() => download('e-1')).called(1);
      expect(
        verify(() => bloc.add(captureAny())).captured.single,
        const RequestDetailEvent.started(),
      );
    });

    testWidgets('Download that opened the link changes nothing: no reload', (
      tester,
    ) async {
      when(() => download(any())).thenAnswer((_) async => const Right(false));
      await pump(
        tester,
        loaded(
          detail(actions: [const RequestActionOffer(kind: 'download_export')]),
        ),
      );

      await tester.tap(find.widgetWithText(DsButton, 'Download'));
      await tester.pump();
      await tester.pump();

      verify(() => download('e-1')).called(1);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('a failed action shows the reason, no reload', (tester) async {
      when(() => download(any())).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 't')),
      );
      await pump(
        tester,
        loaded(
          detail(actions: [const RequestActionOffer(kind: 'download_export')]),
        ),
      );

      await tester.tap(find.widgetWithText(DsButton, 'Download'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('The action did not work. Try again.'), findsOneWidget);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('an action whose id is missing does nothing', (tester) async {
      await pump(
        tester,
        loaded(
          detail(
            actions: [
              const RequestActionOffer(kind: 'download_export'),
              const RequestActionOffer(kind: 'cancel_join_request'),
            ],
            refs: const RequestActionRefs(),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(DsButton, 'Download'));
      await tester.tap(find.widgetWithText(DsButton, 'Cancel request'));
      await tester.pump();

      verifyNever(() => download(any()));
      verifyNever(() => cancel(any()));
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('offline shows the state with Retry', (tester) async {
      await pump(
        tester,
        const RequestDetailState(
          status: StateStatus.error(NoConnectionFailure(source: 't')),
        ),
      );

      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(
        verify(() => bloc.add(captureAny())).captured.single,
        const RequestDetailEvent.started(),
      );
    });

    testWidgets('a retry keeps the error on screen with Retry loading', (
      tester,
    ) async {
      await pump(
        tester,
        const RequestDetailState(
          status: StateStatus.loading(),
          failure: NoConnectionFailure(source: 't'),
        ),
      );

      expect(find.text('No connection'), findsOneWidget);
      final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
      expect(page.primaryActionLoading, isTrue);
    });
  });
}
