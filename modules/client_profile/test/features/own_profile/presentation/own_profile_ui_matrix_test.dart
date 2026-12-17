// The own profile on the real bloc, use cases and repositories with the
// profile server faked, in the Profile tab composition (`OwnProfileHost`):
// what the owner sees for each state of the profile.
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
  /// A new account: no avatar.
  fresh,

  /// An uploaded avatar.
  withAvatar,
}

late ClientProfileLocalizations _l10n;
late ClientFakeEnvironment _env;

final _matrix = <ShownWhen<_State>>[
  ShownWhen(
    'the profile header with Edit',
    brq: 'Own profile',
    when: _State.values.toSet(),
    finder: () => find.byType(ProfileHeader),
  ),
  ShownWhen(
    'the display name',
    brq: 'Own profile',
    when: _State.values.toSet(),
    finder: () => find.text('Aigerim'),
  ),
];

void _seed(_State state) {
  final server = sl<FakeProfileServer>();
  switch (state) {
    case _State.fresh:
      server.seedOwn();
    case _State.withAvatar:
      server.seedOwn(
        avatar: server.newMedia(url: 'https://cdn.example.test/a.jpg'),
      );
  }
}

Future<ClientTestRouter> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  ClientViewer viewer = _owner,
  _State state = _State.fresh,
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
            find.widgetWithText(DsButton, _l10n.ownProfileEdit),
            findsOneWidget,
          );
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
