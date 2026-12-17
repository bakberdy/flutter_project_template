// The other users' public profile (`/user-profile/:userId`, BRQ-02 S1, S2,
// A1, A2, AC1-AC3, AC19) on the real route, bloc, use case and repository,
// with the profile server faked.
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

const _member = ClientViewer.signedIn();
const _guest = ClientViewer.guest;

/// What the server holds about the person whose profile is opened.
enum _Person {
  /// A visible profile with a reputation (rate shown), no Commercial label.
  full,

  /// Visible, the rate hidden below 3 recorded events (S2.2, AC3).
  fewEvents,

  /// Visible, never held a recorded event: no reputation row (S1.2).
  noReputation,

  /// Visible, with the Commercial label (S7).
  commercial,

  /// The owner blocked the viewer (A1, AC2).
  blockedViewer,

  /// Deleted or pending deletion (A2).
  deleted,

  /// No such profile.
  unknown,
}

const _loaded = {
  _Person.full,
  _Person.fewEvents,
  _Person.noReputation,
  _Person.commercial,
};

const _userId = 'user-2';
const _name = 'Dana Serikova';

late ClientProfileLocalizations _l10n;
late ClientFakeEnvironment _env;

/// Words the product never uses about a person (BRQ-02 R10).
final _forbidden = {
  'en': RegExp('verif|safe|checked', caseSensitive: false),
  'ru': RegExp('проверен|проверк|безопасн', caseSensitive: false),
  'kk': RegExp('тексерілген|қауіпсіз', caseSensitive: false),
};

/// What only the owner may see (BRQ-02 R1, AC1).
final _private = RegExp(
  r'reliab|phone|birth|age\b|gender|location|надёжн|телефон|рожден|возраст|'
  'сенімді|туған',
  caseSensitive: false,
);

Finder _moreButton() => find.byWidgetPredicate(
  (widget) => widget is DsIconButton && widget.icon == DsIcons.moreVert,
);

Finder _backButton() => find.byWidgetPredicate(
  (widget) => widget is DsIconButton && widget.icon == DsIcons.arrowBack,
);

final _matrix = <ShownWhen<_Person>>[
  ShownWhen(
    'the profile header with the name',
    brq: 'BRQ-02 S1.1',
    when: _loaded,
    finder: () => find.text(_name),
  ),
  ShownWhen(
    'the profile header',
    brq: 'BRQ-02 S1.1',
    when: _loaded,
    finder: () => find.byType(ProfileHeader),
  ),
  ShownWhen(
    'the stats tiles',
    brq: 'BRQ-02 S1.1',
    when: _loaded,
    finder: () => find.byType(ProfileStats),
  ),
  ShownWhen(
    'the attendance rate with a percent',
    brq: 'BRQ-02 S2.1, R3',
    when: {_Person.full, _Person.commercial},
    finder: () => find.text(_l10n.ownProfilePercent(80)),
  ),
  ShownWhen(
    'the "shown after 3 events" note',
    brq: 'BRQ-02 S2.2, AC3',
    when: {_Person.fewEvents},
    finder: () => find.text(_l10n.ownProfileRateNote),
  ),
  ShownWhen(
    'the attendance rate label',
    brq: 'BRQ-02 S1.2',
    when: {_Person.full, _Person.fewEvents, _Person.commercial},
    finder: () => find.text(_l10n.publicProfileRateLabel),
  ),
  ShownWhen(
    'the cancellations tile',
    brq: 'BRQ-02 S1.2',
    when: {_Person.full, _Person.fewEvents, _Person.commercial},
    finder: () => find.text(_l10n.ownProfileCancellationsLabel),
  ),
  ShownWhen(
    'the Commercial label',
    brq: 'BRQ-02 S7, AC11',
    when: {_Person.commercial},
    finder: () => find.text(_l10n.ownProfileCommercial),
  ),
  ShownWhen(
    'the interests',
    brq: 'BRQ-02 S1.1',
    when: _loaded,
    finder: () => find.text(_l10n.ownProfileInterestsTitle),
  ),
  ShownWhen(
    'the languages',
    brq: 'BRQ-02 S1.1',
    when: _loaded,
    finder: () => find.text(_l10n.ownProfileLanguagesTitle),
  ),
  const ShownWhen(
    'the More button (Report, Block)',
    brq: 'BRQ-11 S3 (report or block a person from the profile)',
    when: _loaded,
    finder: _moreButton,
  ),
  const ShownWhen(
    'the Back button of the header',
    brq: 'spec 102.2 D3 (Back on every state)',
    when: _loaded,
    finder: _backButton,
  ),
  ShownWhen(
    'the reliability card (private to the owner)',
    brq: 'BRQ-02 R1, AC1',
    when: const {},
    finder: () => find.byType(ReliabilityCard),
  ),
  ShownWhen(
    '"Profile not available"',
    brq: 'BRQ-02 A1, AC2',
    when: {_Person.blockedViewer, _Person.unknown},
    finder: () => find.text(_l10n.publicProfileUnavailableTitle),
  ),
  ShownWhen(
    '"Deleted user"',
    brq: 'BRQ-02 A2',
    when: {_Person.deleted},
    finder: () => find.text(_l10n.publicProfileDeletedTitle),
  ),
  ShownWhen(
    'the Back button of the unavailable and deleted states',
    brq: 'BRQ-02 A1, A2; spec 102.2 D3',
    when: {_Person.blockedViewer, _Person.unknown, _Person.deleted},
    finder: () => find.widgetWithText(DsButton, _l10n.publicProfileBack),
  ),
];

void _seed(_Person person) {
  final server = sl<FakeProfileServer>();
  switch (person) {
    case _Person.full:
      server.seedPublic(
        _userId,
        displayName: _name,
        reputation: const FakeReputation(),
      );
    case _Person.fewEvents:
      server.seedPublic(
        _userId,
        displayName: _name,
        reputation: const FakeReputation(
          eventsHeld: 2,
          attendanceRatePercent: null,
        ),
      );
    case _Person.noReputation:
      server.seedPublic(_userId, displayName: _name);
    case _Person.commercial:
      server.seedPublic(
        _userId,
        displayName: _name,
        reputation: const FakeReputation(),
        isCommercial: true,
      );
    case _Person.blockedViewer:
      server.seedPublic(
        _userId,
        displayName: _name,
        state: FakePublicProfileState.blockedViewer,
      );
    case _Person.deleted:
      server.seedPublic(
        _userId,
        displayName: _name,
        state: FakePublicProfileState.deleted,
      );
    case _Person.unknown:
      break;
  }
}

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ClientViewer viewer = _member,
  _Person person = _Person.full,
  String userId = _userId,
  Size size = clientPhoneSize,
  double textScale = 1,
  void Function(FakeProfileServer server)? seedMore,
}) async {
  final env = _env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  _seed(person);
  seedMore?.call(sl<FakeProfileServer>());
  return pumpClientRoutes(
    tester,
    routes: clientProfilePublicRoutes,
    path: ClientProfilePaths.publicProfileOf(userId),
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

void main() {
  group('what each profile state shows to a signed-in viewer', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final person in _Person.values) {
        testWidgets('${person.name} in ${locale.languageCode}', (tester) async {
          await _pump(tester, locale: locale, person: person);
          expect(_env.apiRequestsWithoutFake, isEmpty);
          expectShownWhen(_matrix, person);
          expect(
            FakeCallControl.instance.calls(
              FakePublicProfileRemoteDataSource.getOp,
            ),
            1,
          );
        });
      }
    }
  });

  group('what the viewer must never see', () {
    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      testWidgets('no private field and no forbidden word in '
          '${locale.languageCode}', (tester) async {
        await _pump(tester, locale: locale, person: _Person.commercial);
        final texts = [
          for (final text in tester.widgetList<Text>(find.byType(Text)))
            text.data ?? text.textSpan?.toPlainText() ?? '',
        ];
        expect(texts, isNotEmpty);
        for (final text in texts) {
          expect(
            _private.hasMatch(text),
            isFalse,
            reason: 'BRQ-02 R1, AC1: "$text" speaks of a private field',
          );
          expect(
            (_forbidden[locale.languageCode] ?? RegExp('')).hasMatch(text),
            isFalse,
            reason: 'BRQ-02 R10: "$text" uses a forbidden word',
          );
        }
      });
    }
  });

  group('a guest', () {
    testWidgets('gets no profile field and no profile content (A13, AC13)', (
      tester,
    ) async {
      await _pump(tester, viewer: _guest);
      expect(find.text(_name), findsNothing);
      expect(find.byType(ProfileHeader), findsNothing);
      expect(find.byType(ProfileStats), findsNothing);
      expect(_moreButton(), findsNothing);
      // The module has no wall of its own: the 401 of the server is an error
      // state with Retry, never a profile.
      expect(find.byType(DsAnswerPage), findsOneWidget);
    });
  });

  group('the More menu', () {
    testWidgets('offers Report and Block with the name; Report opens the '
        'report form of the person', (tester) async {
      final shell = await _pump(tester);
      await tester.tap(_moreButton());
      await settleClient(tester);
      expect(find.text(_l10n.publicProfileReport), findsOneWidget);
      expect(find.text(_l10n.publicProfileBlock(_name)), findsOneWidget);
      await tester.tap(find.text(_l10n.publicProfileReport));
      await settleClient(tester);
      expect(shell.pushedPaths, hasLength(1));
      expect(shell.pushedPaths.single, contains(_userId));
      expect(shell.pushedPaths.single, contains(ReportTargetKind.user.name));
    });

    testWidgets('Block opens the block confirmation of the person', (
      tester,
    ) async {
      final shell = await _pump(tester);
      await tester.tap(_moreButton());
      await settleClient(tester);
      await tester.tap(find.text(_l10n.publicProfileBlock(_name)));
      await settleClient(tester);
      expect(shell.pushedPaths, hasLength(1));
      expect(shell.pushedPaths.single, contains(_userId));
    });

    testWidgets("does not offer Report or Block on the viewer's own id "
        '(BRQ-11 A6: own content is not reported)', (tester) async {
      await _pump(
        tester,
        person: _Person.unknown,
        userId: 'user-1',
        seedMore: (server) => server.seedPublic('user-1', displayName: _name),
      );
      expect(find.byType(ProfileHeader), findsOneWidget);
      expect(_moreButton(), findsNothing);
    });
  });

  group('the avatar', () {
    testWidgets('a tap opens it full screen with no action sheet (S9.6, '
        'AC19)', (tester) async {
      await _pump(
        tester,
        person: _Person.noReputation,
        seedMore: (server) => server.seedPublic(
          _userId,
          displayName: _name,
          avatar: FakeMedia(id: 'm-1', url: '/media/m-1.jpg', alt: 'Dana'),
        ),
      );
      await tester.tap(find.byType(DsAvatar));
      await settleClient(tester);
      expect(find.byType(DsBottomSheet<Object?>), findsNothing);
      expect(find.byType(DsListAction), findsNothing);
      expect(find.byType(DsImageViewer), findsOneWidget);
    });

    testWidgets('a tap with no avatar opens nothing', (tester) async {
      await _pump(tester, person: _Person.noReputation);
      await tester.tap(find.byType(DsAvatar));
      await settleClient(tester);
      expect(find.byType(DsImageViewer), findsNothing);
      expect(find.byType(DsListAction), findsNothing);
    });
  });

  group('load failures', () {
    testWidgets('offline shows the offline state with Retry and Back', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      _seed(_Person.full);
      FakeCallControl.instance.failNextOffline(
        FakePublicProfileRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.publicProfileOf(_userId),
      );
      expect(find.text(_l10n.ownProfileOfflineTitle), findsOneWidget);
      expect(find.text(_name), findsNothing);
      expect(
        find.widgetWithText(DsButton, _l10n.ownProfileRetry),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(DsButton, _l10n.publicProfileBack),
        findsOneWidget,
      );
    });

    testWidgets('a server error shows the error state, not a stale profile', (
      tester,
    ) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      _seed(_Person.full);
      FakeCallControl.instance.failNext(
        FakePublicProfileRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.publicProfileOf(_userId),
      );
      expect(find.text(_l10n.publicProfileErrorTitle), findsOneWidget);
      expect(find.text(_name), findsNothing);
    });

    testWidgets('the first load shows the loading state', (tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      _seed(_Person.full);
      FakeCallControl.instance.hold(FakePublicProfileRemoteDataSource.getOp);
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.publicProfileOf(_userId),
      );
      expect(find.text(_l10n.publicProfileLoadingTitle), findsOneWidget);
      expect(find.text(_name), findsNothing);
      FakeCallControl.instance.release(FakePublicProfileRemoteDataSource.getOp);
      await settleClient(tester);
      expect(find.text(_name), findsOneWidget);
    });
  });

  group('loading shows on the Retry button alone', () {
    Future<void> pumpFailed(WidgetTester tester) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      _l10n = await ClientProfileLocalizations.delegate.load(
        const Locale('en'),
      );
      _seed(_Person.full);
      FakeCallControl.instance.failNextOffline(
        FakePublicProfileRemoteDataSource.getOp,
      );
      await pumpClientRoutes(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.publicProfileOf(_userId),
      );
    }

    Finder retry() => find.widgetWithText(DsButton, _l10n.ownProfileRetry);

    testWidgets('a retry that succeeds', (tester) async {
      await pumpFailed(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: retry(),
        operation: FakePublicProfileRemoteDataSource.getOp,
      );
      expect(find.text(_name), findsOneWidget);
    });

    testWidgets('a retry that fails again', (tester) async {
      await pumpFailed(tester);
      await expectActionLoadsOnItsButton(
        tester,
        button: retry(),
        operation: FakePublicProfileRemoteDataSource.getOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(_name), findsNothing);
    });
  });

  group('layout', () {
    testClientLayouts('public profile with long texts', (tester, layout) async {
      final env = await ClientFakeEnvironment.create(viewer: _member);
      addTearDown(env.dispose);
      sl<FakeProfileServer>().seedPublic(
        _userId,
        displayName: 'Aliya-Gulnara Zhaksylykova-Bekmuratkyzy',
        interestIds: [
          for (final category
              in sl<FakeCatalogRemoteDataSource>().seededCategories)
            category.id,
        ],
        languages: const ['ru', 'kk', 'en', 'other'],
        reputation: const FakeReputation(forceMajeureCancellations90d: 2),
        isCommercial: true,
      );
      await layout.pump(
        tester,
        routes: clientProfilePublicRoutes,
        path: ClientProfilePaths.publicProfileOf(_userId),
      );
      expect(find.byType(ProfileHeader), findsOneWidget);
    });
  });
}
