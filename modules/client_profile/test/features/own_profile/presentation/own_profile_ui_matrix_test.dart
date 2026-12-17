// The own profile (BRQ-02 S1-S3, S7, AC1, AC3, AC11) on the real bloc, use
// cases and repositories with the profile server faked, in the Profile tab
// composition (`OwnProfileHost`): what the owner sees for each state of the
// profile, the private reliability and the Commercial badge.
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../support/own_profile_host.dart';

const _owner = ClientViewer.signedIn();

/// What the server holds about the owner.
enum _State {
  /// A new account: no events, no reputation, no reliability yet.
  fresh,

  /// Held 12 recorded events: the rate is shown (S2.1).
  reputation,

  /// Held 2 recorded events: "—" and the note (S2.2, AC3).
  fewEvents,

  /// 7 confirmations, 85 %: a value, no restriction (S3.1).
  reliability,

  /// Below 50 % after 5 confirmations, no appeal made (S3.2, S3.3).
  restricted,

  /// The appeal is under review (S3.4).
  appealUnderReview,

  /// The appeal was upheld (S3.4).
  appealUpheld,

  /// The appeal was rejected (S3.4).
  appealRejected,

  /// "I organize commercially" turned on by the user (S7.1).
  commercialByUser,

  /// The Commercial badge set by a moderator (A11, R9).
  commercialByModerator,
}

const _reason = 'Reliability 40 % is below 50 % after 6 confirmations.';
final _since = DateTime.utc(2026, 11, 3, 12);

late ClientProfileLocalizations _l10n;
late ClientFakeEnvironment _env;

Set<_State> _except(Set<_State> some) => {
  for (final state in _State.values)
    if (!some.contains(state)) state,
};

const _restrictedStates = {
  _State.restricted,
  _State.appealUnderReview,
  _State.appealUpheld,
  _State.appealRejected,
};

const _commercialStates = {
  _State.commercialByUser,
  _State.commercialByModerator,
};

Finder _settingsRow() => find.byWidgetPredicate(
  (widget) => widget is DsSettingsRow && widget.title == _l10n.commercialTitle,
);

final _matrix = <ShownWhen<_State>>[
  ShownWhen(
    'the profile header with Edit and Settings',
    brq: 'BRQ-02 S1, S4.1',
    when: _State.values.toSet(),
    finder: () => find.widgetWithText(DsButton, _l10n.ownProfileEdit),
  ),
  ShownWhen(
    'the stats of events created and attended',
    brq: 'BRQ-02 S1.1, R15',
    when: _State.values.toSet(),
    finder: () => find.text(_l10n.ownProfileEventsAttended),
  ),
  ShownWhen(
    'the attendance rate as a percent',
    brq: 'BRQ-02 S2.1, R3',
    when: {_State.reputation},
    finder: () => find.text(_l10n.ownProfilePercent(80)),
  ),
  ShownWhen(
    'the "shown after 3 events" note under a dash',
    brq: 'BRQ-02 S2.2, AC3',
    when: {_State.fewEvents},
    finder: () => find.text(_l10n.ownProfileRateNote),
  ),
  ShownWhen(
    'the cancellations tile',
    brq: 'BRQ-02 S1.2',
    when: {_State.reputation, _State.fewEvents},
    finder: () => find.text(_l10n.ownProfileCancellationsLabel),
  ),
  ShownWhen(
    'the reliability card, only for its owner',
    brq: 'BRQ-02 S3.1, R1, R4, AC1',
    when: _State.values.toSet(),
    finder: () => find.byType(ReliabilityCard),
  ),
  ShownWhen(
    'the reliability title',
    brq: 'BRQ-02 S3.1',
    when: _State.values.toSet(),
    finder: () => find.text(_l10n.ownReliabilityTitle),
  ),
  ShownWhen(
    'the reliability note "shown after 5 confirmations"',
    brq: 'BRQ-02 S3.2 (a value only after 5 confirmations)',
    when: _except({_State.reliability, ..._restrictedStates}),
    finder: () => find.text(_l10n.ownReliabilityPending),
  ),
  ShownWhen(
    'the reliability value with the confirmations it is based on',
    brq: 'BRQ-02 S3.1',
    when: {_State.reliability},
    finder: () => find.text(_l10n.ownReliabilityBasedOn(7)),
  ),
  ShownWhen(
    'the restriction with its reason',
    brq: 'BRQ-02 S3.3, R5 (reason shown)',
    when: _restrictedStates,
    finder: () => find.textContaining(_reason),
  ),
  ShownWhen(
    'the Appeal action',
    brq: 'BRQ-02 S3.3, R5 (appeal available until one is made)',
    when: {_State.restricted},
    finder: () => find.widgetWithText(DsButton, _l10n.ownReliabilityAppeal),
  ),
  ShownWhen(
    'the appeal status "under review"',
    brq: 'BRQ-02 S3.4, R5',
    when: {_State.appealUnderReview},
    finder: () => find.textContaining(_l10n.ownReliabilityAppealUnderReview),
  ),
  ShownWhen(
    'the appeal status "upheld"',
    brq: 'BRQ-02 S3.4, R5',
    when: {_State.appealUpheld},
    finder: () => find.textContaining(_l10n.ownReliabilityAppealUpheld),
  ),
  ShownWhen(
    'the appeal status "rejected"',
    brq: 'BRQ-02 S3.4, R5',
    when: {_State.appealRejected},
    finder: () => find.textContaining(_l10n.ownReliabilityAppealRejected),
  ),
  ShownWhen(
    'the Commercial label on the profile',
    brq: 'BRQ-02 S7.2, R9',
    when: _commercialStates,
    finder: () => find.text(_l10n.ownProfileCommercial),
  ),
  const ShownWhen(
    'the "I organize commercially" switch (it is in Settings)',
    brq: 'BRQ-02 S7.1',
    when: {},
    finder: _settingsRow,
  ),
];

void _seed(_State state) {
  final server = sl<FakeProfileServer>();
  switch (state) {
    case _State.fresh:
      server.seedOwn(
        eventsCreated: 0,
        eventsAttended: 0,
        monthsOnPlatform: 0,
      );
    case _State.reputation:
      server.seedOwn(reputation: const FakeReputation());
    case _State.fewEvents:
      server.seedOwn(
        reputation: const FakeReputation(
          eventsHeld: 2,
          attendanceRatePercent: null,
        ),
      );
    case _State.reliability:
      server.seedOwn(reliabilityPercent: 85, confirmationsCounted: 7);
    case _State.restricted:
    case _State.appealUnderReview:
    case _State.appealUpheld:
    case _State.appealRejected:
      server.seedOwn(
        reliabilityPercent: 40,
        confirmationsCounted: 6,
        restriction: FakeRestriction(
          since: _since,
          reason: _reason,
          appealStatus: switch (state) {
            _State.appealUnderReview => 'under_review',
            _State.appealUpheld => 'upheld',
            _State.appealRejected => 'rejected',
            _ => null,
          },
        ),
      );
    case _State.commercialByUser:
      server.seedOwn(isCommercial: true, commercialSetBy: 'user');
    case _State.commercialByModerator:
      server.seedOwn(isCommercial: true, commercialSetBy: 'moderator');
  }
}

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ClientViewer viewer = _owner,
  _State state = _State.reputation,
}) async {
  final env = _env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  _seed(state);
  return pumpClientRoutes(
    tester,
    routes: [ownProfileHostRoute, profileEditorHostRoute],
    path: OwnProfileTestPaths.host,
    locale: locale,
    size: const Size(360, 1600),
  );
}

void main() {
  group('what the owner sees for each state of the profile', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final state in _State.values) {
        testWidgets('${state.name} in ${locale.languageCode}', (tester) async {
          await _pump(tester, locale: locale, state: state);
          expect(_env.apiRequestsWithoutFake, isEmpty);
          expectShownWhen(_matrix, state);
          expect(
            FakeCallControl.instance.calls(
              FakeOwnProfileRemoteDataSource.getOp,
            ),
            1,
          );
        });
      }
    }
  });
}
