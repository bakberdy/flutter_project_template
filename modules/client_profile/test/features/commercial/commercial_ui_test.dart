// The Commercial badge (BRQ-02 S7, A11, R9, R10, AC11) on the real bloc, use
// case and repository with the profile server faked, with the own profile
// beside it: who has it, where it shows, what the switch does, and the
// loading state of the switch while it saves.
import 'package:client_profile/client_profile.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../own_profile/support/own_profile_host.dart';
import '../own_profile/support/profile_ui_finders.dart';

const _owner = ClientViewer.signedIn();

late ClientProfileLocalizations _l10n;

/// What the server holds about the badge of the owner.
enum _Badge { off, byUser, byModerator }

Finder _row() => find.byWidgetPredicate(
  (widget) => widget is DsSettingsRow && widget.title == _l10n.commercialTitle,
);

DsSettingsRow _rowWidget(WidgetTester tester) =>
    tester.widget<DsSettingsRow>(_row());

Future<ClientTestRouter> _pump(
  WidgetTester tester,
  _Badge badge, {
  Locale locale = const Locale('en'),
}) async {
  final env = await ClientFakeEnvironment.create(viewer: _owner);
  addTearDown(env.dispose);
  _l10n = await ClientProfileLocalizations.delegate.load(locale);
  sl<FakeProfileServer>().seedOwn(
    isCommercial: badge != _Badge.off,
    commercialSetBy: switch (badge) {
      _Badge.off => null,
      _Badge.byUser => 'user',
      _Badge.byModerator => 'moderator',
    },
  );
  return pumpClientRoutes(
    tester,
    routes: [commercialHostRoute, profileEditorHostRoute],
    path: OwnProfileTestPaths.commercial,
    locale: locale,
    size: const Size(360, 1600),
  );
}

final _matrix = <ShownWhen<_Badge>>[
  ShownWhen(
    'the Commercial label under the name',
    brq: 'BRQ-02 S7.2, AC11, R9',
    when: {_Badge.byUser, _Badge.byModerator},
    finder: () => find.text(_l10n.ownProfileCommercial),
  ),
  ShownWhen(
    'the switch group',
    brq: 'BRQ-02 S7.1',
    when: _Badge.values.toSet(),
    finder: _row,
  ),
  ShownWhen(
    'the explanation of when the label is mandatory',
    brq: 'BRQ-02 R9',
    when: {_Badge.off, _Badge.byUser},
    finder: () => find.text(_l10n.commercialDescription),
  ),
  ShownWhen(
    'the moderator note',
    brq: 'BRQ-02 A11, S7.1 (a moderator sets it)',
    when: {_Badge.byModerator},
    finder: () => find.text(_l10n.commercialSetByModerator),
  ),
];

void main() {
  group('who has the badge and where it shows', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final badge in _Badge.values) {
        testWidgets('${badge.name} in ${locale.languageCode}', (tester) async {
          await _pump(tester, badge, locale: locale);
          expectShownWhen(_matrix, badge);
          final row = _rowWidget(tester);
          expect(row.selected, badge != _Badge.off);
          expect(
            row.enabled,
            badge != _Badge.byModerator,
            reason: 'a moderator-set badge cannot be turned off (A11)',
          );
        });
      }
    }

    testWidgets('the label never says verified, safe or checked (R10)', (
      tester,
    ) async {
      for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
        await _pump(tester, _Badge.byUser, locale: locale);
        final pattern = switch (locale.languageCode) {
          'ru' => RegExp('проверен|проверк|безопасн', caseSensitive: false),
          'kk' => RegExp('тексерілген|қауіпсіз', caseSensitive: false),
          _ => RegExp('verif|safe|checked', caseSensitive: false),
        };
        for (final text in shownTexts(tester)) {
          expect(pattern.hasMatch(text), isFalse, reason: '"$text"');
        }
      }
    });
  });

  group('turning the badge on and off', () {
    testWidgets('on: the profile shows Commercial and the server keeps it', (
      tester,
    ) async {
      await _pump(tester, _Badge.off);
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
      await tester.tap(_row());
      await settleClient(tester);
      expect(sl<FakeProfileServer>().own.isCommercial, isTrue);
      expect(find.text(_l10n.ownProfileCommercial), findsOneWidget);
      expect(_rowWidget(tester).selected, isTrue);
    });

    testWidgets('off by the user: the label goes', (tester) async {
      await _pump(tester, _Badge.byUser);
      await tester.tap(_row());
      await settleClient(tester);
      expect(sl<FakeProfileServer>().own.isCommercial, isFalse);
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
      expect(_rowWidget(tester).selected, isFalse);
    });

    testWidgets('a moderator-set badge ignores taps and sends nothing', (
      tester,
    ) async {
      await _pump(tester, _Badge.byModerator);
      await tester.tap(_row(), warnIfMissed: false);
      await settleClient(tester);
      expect(
        FakeCallControl.instance.calls(FakeCommercialRemoteDataSource.setOp),
        0,
      );
      expect(find.text(_l10n.ownProfileCommercial), findsOneWidget);
    });

    testWidgets('a moderator set it after the profile loaded: the server '
        'refuses and the reason shows', (tester) async {
      await _pump(tester, _Badge.byUser);
      sl<FakeProfileServer>().own.commercialSetBy = 'moderator';
      await tester.tap(_row());
      await settleClient(tester);
      expect(findSnackbarText(_l10n.commercialSetByModerator), findsOneWidget);
      expect(sl<FakeProfileServer>().own.isCommercial, isTrue);
      expect(_rowWidget(tester).selected, isTrue);
    });

    testWidgets('a failed save tells the failure and keeps the old value', (
      tester,
    ) async {
      await _pump(tester, _Badge.off);
      FakeCallControl.instance.failNext(FakeCommercialRemoteDataSource.setOp);
      await tester.tap(_row());
      await settleClient(tester);
      expect(findSnackbar(), findsOneWidget);
      expect(_rowWidget(tester).selected, isFalse);
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
    });
  });

  group('loading shows on the switch alone', () {
    testWidgets('turning it on', (tester) async {
      await _pump(tester, _Badge.off);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
      );
      expect(find.text(_l10n.ownProfileCommercial), findsOneWidget);
    });

    testWidgets('turning it on fails', (tester) async {
      await _pump(tester, _Badge.off);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_rowWidget(tester).selected, isFalse);
    });

    testWidgets('turning it off', (tester) async {
      await _pump(tester, _Badge.byUser);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
      );
      expect(find.text(_l10n.ownProfileCommercial), findsNothing);
    });

    testWidgets('turning it off fails', (tester) async {
      await _pump(tester, _Badge.byUser);
      await expectActionLoadsOnItsButton(
        tester,
        button: _row(),
        operation: FakeCommercialRemoteDataSource.setOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(_rowWidget(tester).selected, isTrue);
    });
  });
}
