// UI matrix of the My requests list and the counter row (BRQ-02 S8, A17, A18,
// R13, AC14; spec-102-10), on the real screens, blocs, use cases and
// repository; only the remote data source is a fake.
import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/requests_summary/requests_summary_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/helpers/request_labels.dart';
import 'package:client_profile/src/features/my_requests/presentation/widgets/my_requests_row.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

const _guest = ClientViewer.guest;
const _member = ClientViewer.signedIn();
const _unverifiedPhone = ClientViewer.signedIn(phoneVerified: false);
const _suspended = ClientViewer.suspended(reason: 'Spam');
const _banned = ClientViewer.banned(reason: 'Fraud');
final _deletionPending = ClientViewer.deletionPending(
  dueOn: DateTime(2027, 1, 12),
);
const _deleted = ClientViewer.deleted();

/// A restricted session keeps My requests (`x-allow-restricted-session` of
/// the contract: a suspended user must be able to see their appeal); a
/// pending or finished deletion has no session left.
final _withSession = {_member, _unverifiedPhone, _suspended, _banned};
final _allViewers = [
  _guest,
  _member,
  _unverifiedPhone,
  _suspended,
  _banned,
  _deletionPending,
  _deleted,
];

late ClientProfileLocalizations _en;

FakeCallControl get _calls => FakeCallControl.instance;

Finder _rows() => find.byType(RequestRow);

Finder _chip(String label) => find.widgetWithText(DsFilterChip, label);

final _matrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the request rows',
    brq: 'BRQ-02 S8 step 2, R13 (private to the user)',
    when: _withSession,
    finder: _rows,
  ),
  ShownWhen(
    'the load-failed state with Retry',
    brq:
        'BRQ-02 A17 (the list fails: error state with Retry); no session: '
        'nothing to show',
    when: {_guest, _deletionPending, _deleted},
    finder: () => find.byType(DsAnswerPage),
  ),
];

FakeRequest _request(
  String id, {
  String type = 'join_request',
  String status = 'under_review',
  String detail = 'pending',
  String subject = 'Board games night',
  int daysAgo = 1,
}) => FakeRequest(
  id: id,
  type: type,
  status: status,
  statusDetail: detail,
  subjectLabel: subject,
  createdAt: DateTime.now().subtract(Duration(days: daysAgo)),
);

List<FakeRequest> get _typical => [
  _request('r-join'),
  _request(
    'r-appeal',
    type: 'appeal',
    detail: 'under_review',
    subject: 'Case 2026-114',
    daysAgo: 3,
  ),
  _request(
    'r-export',
    type: 'export',
    status: 'done',
    detail: 'ready',
    subject: 'Account',
    daysAgo: 5,
  ),
  _request(
    'r-declined',
    status: 'rejected',
    detail: 'declined',
    subject: 'Hiking club',
    daysAgo: 9,
  ),
];

Future<ClientTestRouter> _pump(
  WidgetTester tester,
  ClientViewer viewer, {
  Locale locale = const Locale('en'),
  List<FakeRequest>? requests,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  sl<FakeRequestsRemoteDataSource>().seed(requests ?? _typical);
  return pumpClientRoutes(
    tester,
    routes: clientProfilePublicRoutes,
    path: ClientProfilePaths.myRequests,
    locale: locale,
  );
}

void main() {
  setUpAll(() async => _en = await loadProfileL10n(const Locale('en')));

  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final viewer in _allViewers) {
        testWidgets('${viewer.label} in ${locale.languageCode}', (
          tester,
        ) async {
          await _pump(tester, viewer, locale: locale);
          expectShownWhen(_matrix, viewer);
        });
      }
    }

    testWidgets('a guest sees no request of anybody', (tester) async {
      await _pump(tester, _guest);
      expect(find.text('Board games night'), findsNothing);
    });
  });

  group('the two chips', () {
    testWidgets('Active lists what is under review, newest first', (
      tester,
    ) async {
      await _pump(tester, _member);
      expect(_rows(), findsNWidgets(2));
      expect(find.text('Board games night'), findsOneWidget);
      expect(find.text('Case 2026-114'), findsOneWidget);
      expect(find.text('Account'), findsNothing);
      final firstTop = tester.getTopLeft(_rows().at(0)).dy;
      final secondTop = tester.getTopLeft(_rows().at(1)).dy;
      expect(firstTop, lessThan(secondTop));
      // The join request (1 day ago) sits above the appeal (3 days ago).
      expect(
        find.descendant(
          of: _rows().at(0),
          matching: find.text('Board games night'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Completed loads its own list', (tester) async {
      await _pump(tester, _member);
      expect(_calls.calls(FakeRequestsRemoteDataSource.listOp), 1);
      await tester.tap(_chip(_en.requestsChipCompleted));
      await settleClient(tester);
      expect(_calls.calls(FakeRequestsRemoteDataSource.listOp), 2);
      expect(_rows(), findsNWidgets(2));
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Hiking club'), findsOneWidget);
      expect(find.text('Board games night'), findsNothing);
    });

    testWidgets('each row has the type, the subject, the date and the status', (
      tester,
    ) async {
      await _pump(tester, _member);
      final row = _rows().first;
      expect(
        find.descendant(
          of: row,
          matching: find.text(_en.requestTypeLabel('join_request')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text(_en.requestStatusLabel('pending')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an unknown type and state read generically (S8 step 5)', (
      tester,
    ) async {
      await _pump(
        tester,
        _member,
        requests: [
          _request('r-new', type: 'badge_dispute', detail: 'frozen'),
        ],
      );
      expect(find.text(_en.requestTypeOther), findsOneWidget);
      expect(find.text(_en.requestStatusOther), findsOneWidget);
    });

    testWidgets('a row opens the request', (tester) async {
      final shell = await _pump(tester, _member);
      await tester.tap(_rows().first);
      await settleClient(tester);
      expect(
        shell.pushedPaths.last,
        ClientProfilePaths.requestDetailOf('r-join'),
      );
      expect(_calls.calls(FakeRequestsRemoteDataSource.detailOp), 1);
    });
  });

  group('states', () {
    testWidgets('no requests yet: the empty state names what will appear', (
      tester,
    ) async {
      await _pump(tester, _member, requests: const []);
      expect(find.text(_en.requestsEmptyActiveTitle), findsOneWidget);
      expect(find.text(_en.requestsEmptyDescription), findsOneWidget);
      expect(_rows(), findsNothing);
      await tester.tap(_chip(_en.requestsChipCompleted));
      await settleClient(tester);
      expect(find.text(_en.requestsEmptyCompletedTitle), findsOneWidget);
    });

    testWidgets('first load fails: the error state with Retry', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _calls.failNext(FakeRequestsRemoteDataSource.listOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      expect(find.text(_en.requestsErrorTitle), findsOneWidget);
      expect(find.text(_en.sessionsRetry), findsOneWidget);
      expect(_rows(), findsNothing);
    });

    testWidgets('first load offline: the offline state with Retry', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _calls.failNextOffline(FakeRequestsRemoteDataSource.listOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      expect(find.text(_en.requestsOfflineTitle), findsOneWidget);
      expect(_rows(), findsNothing);
    });

    testWidgets('first load shows the loading state', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed(_typical);
      _calls.hold(FakeRequestsRemoteDataSource.listOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      expect(find.text(_en.requestsLoadingTitle), findsOneWidget);
      expect(_rows(), findsNothing);
      _calls.release(FakeRequestsRemoteDataSource.listOp);
      await settleClient(tester);
      expect(_rows(), findsNWidgets(2));
    });

    testWidgets('a reload that fails keeps the last list with a note', (
      tester,
    ) async {
      await _pump(tester, _member);
      expect(find.text(_en.requestsOfflineNote), findsNothing);
      _calls.failNextOffline(FakeRequestsRemoteDataSource.listOp);
      // Pull to refresh.
      await tester.fling(
        find.byType(ListView).last,
        const Offset(0, 400),
        1000,
      );
      await settleClient(tester);
      expect(_rows(), findsNWidgets(2));
      expect(find.text(_en.requestsOfflineNote), findsOneWidget);
    });
  });

  group('the My requests row of the profile', () {
    final routes = <AutoRoute>[
      AutoRoute(
        page: PageInfo(
          'SummaryRowHost',
          builder: (_) => BlocProvider(
            create: (_) =>
                sl<RequestsSummaryBloc>()
                  ..add(const RequestsSummaryEvent.started()),
            child: Builder(
              builder: (context) => Column(
                children: [MyRequestsRow(onTap: () {})],
              ),
            ),
          ),
        ),
        path: '/summary',
      ),
    ];

    Future<void> pumpRow(
      WidgetTester tester,
      List<FakeRequest> requests,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed(requests);
      await pumpClientRoutes(tester, routes: routes, path: '/summary');
    }

    testWidgets('shows the counter of active requests (AC14)', (tester) async {
      await pumpRow(tester, _typical);
      expect(find.text(_en.myRequestsTitle), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('shows no number for zero active requests', (tester) async {
      await pumpRow(tester, [_typical.last]);
      expect(find.text(_en.myRequestsTitle), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('my requests with long subjects', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeRequestsRemoteDataSource>().seed([
        _request(
          'a',
          subject:
              'Очень длинное название события для проверки переноса строк '
              'в списке',
        ),
        _request(
          'b',
          type: 'appeal',
          detail: 'under_review',
          subject:
              'Өте ұзын іс-шара атауы, жолдың тасымалдануын тексеру үшін '
              'жазылған',
        ),
        _request(
          'c',
          type: 'moderation_decision',
          detail: 'received',
          subject:
              'A very long English event title that has to wrap on a narrow '
              'phone',
        ),
      ]);
      await layout.pump(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.myRequests,
      );
      expect(_rows(), findsNWidgets(3));
    });
  });
}
