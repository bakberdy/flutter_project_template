// The sample data sources live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/features/auth/data/datasources/sample_otp.dart';
import 'package:client_test_support/src/client_app/client_app_handle.dart';
import 'package:client_test_support/src/client_app/client_app_shell_finders.dart';
import 'package:client_test_support/src/client_auth/sample_viewer_bridge.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The digits of the phone [signInThroughTheApp] types, in the country the
/// field starts with.
const String clientAppPhoneDigits = '2025550143';

/// The number as the sample data sees it.
const String clientAppPhoneE164 = '+1$clientAppPhoneDigits';

/// Signs in the way a person does, through the real auth flow of the app
/// that is already open (a sign-in wall or ⊕ opened it): types the phone,
/// asks for the code, types the valid code of the sample data.
///
/// [account] is who the number belongs to; the sample data answers with it
/// and the real `UserBloc` then loads it.
Future<void> signInThroughTheApp(
  WidgetTester tester, {
  ClientViewer account = const ClientViewer.signedIn(),
}) async {
  sl<SampleAccounts>().seedAccount(
    clientAppPhoneE164,
    viewer: account,
  );
  await _typePhoneAndCode(tester);
}

/// Goes through the real auth flow with a number that has no account: the
/// sample data asks for a registration, and the app opens it.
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
  await tester.enterText(code, SampleOtp.validCode);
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
