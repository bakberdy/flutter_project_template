// The own profile on the real bloc, use cases and repositories with the
// sample account, in the Profile tab composition (`OwnProfileHost`):
// what the owner sees for each state of the profile.
import 'package:client_profile/client_profile.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/account_header.dart';
import 'package:client_profile/src/features/profile_editor/presentation/profile_editor_presentation.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/own_profile_host.dart';

const _owner = ClientViewer.signedIn();

/// What the account holds.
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
    'the account header',
    when: _State.values.toSet(),
    finder: () => find.byType(AccountHeader),
  ),
  ShownWhen(
    'the display name',
    when: _State.values.toSet(),
    finder: () => find.text('Aigerim'),
  ),
];

void _seed(_State state) {
  final account = sl<SampleAccountState>()..displayName = 'Aigerim';
  if (state == _State.withAvatar) {
    account.avatarUrl = 'https://cdn.example.test/a.jpg';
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
    routes: [ownProfileHostRoute],
    path: OwnProfileTestPaths.host,
    locale: locale,
    size: const Size(360, 1600),
    wrap: (app) => ProfileEditorHost(child: app),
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
            find.widgetWithText(DsButton, _l10n.photoChange),
            findsOneWidget,
          );
          expect(
            FakeCallControl.instance.calls(
              SampleOwnProfileRemoteDataSource.getOp,
            ),
            1,
          );
        });
      }
    }
  });
}
