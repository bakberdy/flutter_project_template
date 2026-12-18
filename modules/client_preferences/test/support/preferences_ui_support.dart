// Shared pump helpers of the UI tests of client_preferences: the real screens
// through the module's real routes, on the real blocs, use cases and
// repositories; only the data sources are samples and the platform language
// channel are fakes (`client_test_support`).
import 'package:auto_route/auto_route.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Paths of the module's routes at the root of the test router.
const settingsPath = '/settings';
const appearancePath = '/appearance';
const localePath = '/locale';

/// The module's routes at the root of the test router (the app nests them in
/// the profile tab under relative paths, which a root router cannot take).
final preferencesTestRoutes = <AutoRoute>[
  AutoRoute(page: SettingsRoute.page, path: settingsPath),
  AutoRoute(page: UserPreferencesAppearanceRoute.page, path: appearancePath),
  AutoRoute(page: UserPreferencesLocaleRoute.page, path: localePath),
  ...clientPreferencesLegalRoutes,
];

/// Tall enough for the whole Settings list, so a lazily built list shows
/// every row it has (a row that is not built would pass for "absent").
const tallPhone = Size(360, 2400);

const acceptedFailure = (statusCode: 500, errorCode: 'INTERNAL_ERROR');

Future<ClientPreferencesLocalizations> loadPreferencesL10n(Locale locale) =>
    ClientPreferencesLocalizations.delegate.load(locale);

/// Starts the environment for [viewer] and pumps the screen at [path].
Future<ClientTestRouter> pumpPreferences(
  WidgetTester tester,
  ClientViewer viewer, {
  String path = settingsPath,
  Locale locale = const Locale('en'),
  Size size = tallPhone,
  double textScale = 1,
  void Function(SampleSettingsDataSource settings)? seed,
  void Function(SampleLegalDocumentsDataSource documents)? seedLegal,
}) async {
  final env = await ClientFakeEnvironment.create(viewer: viewer);
  addTearDown(env.dispose);
  seed?.call(sl<SampleSettingsDataSource>());
  seedLegal?.call(sl<SampleLegalDocumentsDataSource>());
  return pumpClientRoutes(
    tester,
    routes: preferencesTestRoutes,
    path: path,
    locale: locale,
    size: size,
    textScale: textScale,
  );
}

/// The `LocaleBloc` the pumped screen reads (the app starts it in `app.dart`).
LocaleBloc localeBlocOf(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first).read<LocaleBloc>();

/// The `ThemeBloc` the pumped screen reads.
ThemeBloc themeBlocOf(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first).read<ThemeBloc>();

/// Starts the locale bloc as `app.dart` does and lets it load.
Future<void> startLocale(WidgetTester tester) async {
  localeBlocOf(tester).add(const LocaleEvent.started(deviceLanguageCode: 'en'));
  await settleClient(tester);
}

/// Starts the theme bloc as the app does and lets it load.
Future<void> startTheme(WidgetTester tester) async {
  themeBlocOf(tester).start(systemThemeMode: UserTheme.light);
  await settleClient(tester);
}
