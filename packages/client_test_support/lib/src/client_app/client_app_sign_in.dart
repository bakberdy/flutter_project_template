import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_auth/fake_auth_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// The digits of the phone [signInThroughTheApp] types (a Kazakh number).
const String clientAppPhoneDigits = '7011234567';

/// The number as the fake server sees it.
const String clientAppPhoneE164 = '+7$clientAppPhoneDigits';

/// Signs in the way a person does, through the real auth flow of the app
/// that is already open (a sign-in wall or ⊕ opened it): types the phone,
/// asks for the code, types the good code of the fake server.
///
/// [account] is who the number belongs to; the fake server answers with it
/// and the real `UserBloc` then loads it.
Future<void> signInThroughTheApp(
  WidgetTester tester, {
  ClientViewer account = const ClientViewer.signedIn(),
}) async {
  sl<FakeAuthRemoteDataSource>().seedAccount(
    clientAppPhoneE164,
    viewer: account,
  );
  await _typePhoneAndCode(tester);
}

/// Goes through the real auth flow with a number that has no account: the
/// fake server answers `registration_required`, and the app opens the
/// registration (BRQ-01 S5).
Future<void> signInWithoutAccountThroughTheApp(WidgetTester tester) =>
    _typePhoneAndCode(tester);

Future<void> _typePhoneAndCode(WidgetTester tester) async {
  final locale = Localizations.localeOf(
    tester.element(find.byType(DsPhoneField)),
  );
  final l10n = await ClientAuthLocalizations.delegate.load(locale);

  final phone = find.descendant(
    of: find.byType(DsPhoneField),
    matching: find.byType(EditableText),
  );
  await tester.enterText(phone, clientAppPhoneDigits);
  await tester.pump();
  final getCode = find.widgetWithText(DsButton, l10n.authGetCode);
  await tapVisible(tester, getCode);

  final code = find.descendant(
    of: find.byType(DsOtpInput),
    matching: find.byType(EditableText),
  );
  await tester.enterText(code, FakeAuthRemoteDataSource.validCode);
  await settleApp(tester, seconds: 3);
}

/// Signs the user out the way the account screens do: asks the app's
/// `CoreNavigationBloc` for the logout, which the real `App` turns into the
/// session end (pending intent cleared, tokens cleared, guest shell).
Future<void> signOutThroughTheApp(WidgetTester tester) async {
  final context = tester.element(find.byType(Navigator).first);
  context.read<CoreNavigationBloc>().add(const CoreNavigationEvent.loggedOut());
  await settleApp(tester, seconds: 3);
}
