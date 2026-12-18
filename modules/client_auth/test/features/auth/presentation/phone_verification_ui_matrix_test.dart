// The phone verification the `PhoneVerificationGate` opens before a first
// join or publication on the real screens, blocs, use cases and
// repositories. The flow is
// pushed over a host page, as the app pushes it over the shell, and pops
// with true once verified and false when closed.
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_resend_countdown.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_ui_support.dart';

const _unverified = ClientViewer.signedIn(phoneVerified: false);
const _verified = ClientViewer.signedIn();
const _goodCode = SampleOtp.validCode;

/// What the phone step shows for each viewer that can reach it. Only a
/// signed-in account with an unverified phone is offered the flow; a
/// signed-out person never is.
final _matrix = <ShownWhen<ClientViewer>>[
  ShownWhen(
    'the phone field and Get code',
    brq: 'verified accounts only',
    when: {_unverified},
    finder: () => find.byType(DsPhoneField),
  ),
  ShownWhen(
    'the close button of the flow',
    brq: 'backing out ends the flow as not verified',
    when: {_unverified},
    finder: () => find.byType(DsAppBar),
  ),
];

void main() {
  late ClientFakeEnvironment env;

  /// Pumps a host page and pushes the flow over it, as the gate does.
  Future<({ClientTestRouter shell, Future<Object?> result})> openFlow(
    WidgetTester tester, {
    ClientViewer viewer = _unverified,
    Locale locale = const Locale('en'),
    Size size = clientPhoneSize,
    double textScale = 1,
  }) async {
    env = await createAuthEnvironment(viewer: viewer);
    final shell = await pumpClientRoutes(
      tester,
      routes: authUiRoutes,
      path: hostPath,
      locale: locale,
      size: size,
      textScale: textScale,
    );
    final result = shell.root.pushPath<Object?>(phoneVerificationPath);
    await settleClient(tester);
    return (shell: shell, result: result);
  }

  Future<void> sendNumber(WidgetTester tester, Locale locale) async {
    final l10n = await l10nOf(locale);
    await typeInto(tester, phoneInput(), phoneDigits);
    await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(codeInput(), code);
    await settleClient(tester);
  }

  SamplePhoneVerificationDataSource server() =>
      sl<SamplePhoneVerificationDataSource>();

  int calls(String op) => server().behavior.calls(op);

  group('who reaches the phone step', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets(
        'an account with an unverified phone, ${locale.languageCode}',
        (tester) async {
          await openFlow(tester, locale: locale);
          final l10n = await l10nOf(locale);
          expect(find.text(l10n.phoneVerificationHeadline), findsOneWidget);
          expect(find.text(l10n.phoneVerificationDescription), findsOneWidget);
          expectShownWhen(_matrix, _unverified);
          expect(find.text('+7'), findsOneWidget);
          expect(env.apiRequestsWithoutFake, isEmpty);
        },
      );
    }

    testWidgets(
      'the flow shows nothing a signed-out person could use: one who gets '
      'here is refused by the server and no code step opens',
      (
        tester,
      ) async {
        await openFlow(tester, viewer: ClientViewer.guest);
        await sendNumber(tester, const Locale('en'));
        expect(find.byType(DsOtpInput), findsNothing);
        expect(server().codes.requestedPhones, isEmpty);
        expect(find.byType(DsPhoneField), findsOneWidget);
      },
    );
  });

  group('the phone step', () {
    testWidgets('an incomplete number: inline error and no request', (
      tester,
    ) async {
      await openFlow(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), '70112');
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.text(l10n.authPhoneInvalid), findsOneWidget);
      expect(calls(SamplePhoneVerificationDataSource.requestCodeOp), 0);
    });

    testWidgets('a full number sends one code and opens the code step', (
      tester,
    ) async {
      await openFlow(tester);
      await sendNumber(tester, const Locale('en'));
      expect(server().codes.requestedPhones, [phoneE164]);
      expect(find.byType(DsOtpInput), findsOneWidget);
    });

    testWidgets('Get code loads on its own button: success', (tester) async {
      await openFlow(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), phoneDigits);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.authGetCode),
        operation: SamplePhoneVerificationDataSource.requestCodeOp,
        sample: sl<SamplePhoneVerificationDataSource>().behavior,
      );
    });

    testWidgets('Get code loads on its own button: failure', (tester) async {
      await openFlow(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), phoneDigits);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.authGetCode),
        operation: SamplePhoneVerificationDataSource.requestCodeOp,
        sample: sl<SamplePhoneVerificationDataSource>().behavior,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(DsOtpInput), findsNothing);
      // The message does not hide the button the person taps to try again.
      expectSnackbarClearOf(tester, buttonLabelled(l10n.authGetCode));
    });

    testWidgets('a limit opens the sheet with the exact retry time; Back '
        'keeps the number on screen', (tester) async {
      await openFlow(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), phoneDigits);
      sl<SamplePhoneVerificationDataSource>().behavior.failNext(
        SamplePhoneVerificationDataSource.requestCodeOp,
        statusCode: 429,
        errorCode: 'OTP_NUMBER_LIMIT_REACHED',
        retryAt: clock.now().add(const Duration(minutes: 45)),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.byType(AuthOtpLimitSheet), findsOneWidget);
      expect(
        tester.widget<DsButton>(buttonLabelled(l10n.authLimitRetry)).onPressed,
        isNull,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.authLimitBack));
      expect(find.byType(AuthOtpLimitSheet), findsNothing);
      expect(find.byType(DsPhoneField), findsOneWidget);
      expect(calls(SamplePhoneVerificationDataSource.requestCodeOp), 1);
    });

    testWidgets('closing the flow ends it as not verified and sends '
        'nothing', (tester) async {
      final flow = await openFlow(tester);
      await tapAndSettle(tester, await appBarBackButton(const Locale('en')));
      expect(await flow.result, isFalse);
      expect(find.byType(DsPhoneField), findsNothing);
      expect(calls(SamplePhoneVerificationDataSource.requestCodeOp), 0);
      expect(sl<ClientViewerSession>().viewer.phoneVerified, isFalse);
    });
  });

  group('the code step', () {
    testWidgets('a right code verifies the phone: a success Snackbar, the '
        'flow pops true, the user is read again', (tester) async {
      final flow = await openFlow(tester);
      await sendNumber(tester, const Locale('en'));
      await enterCode(tester, _goodCode);
      final l10n = await l10nOf(const Locale('en'));
      expect(await flow.result, isTrue);
      expect(refreshUserCommands(flow.shell), 1);
      expect(sl<ClientViewerSession>().viewer.phoneVerified, isTrue);
      expect(find.text(l10n.phoneVerificationDone), findsOneWidget);
    });

    testWidgets('a wrong code: attempts left, field cleared; the third '
        'invalidates it and resend is ready', (tester) async {
      final flow = await openFlow(tester);
      await sendNumber(tester, const Locale('en'));
      final l10n = await l10nOf(const Locale('en'));
      await enterCode(tester, '111111');
      expect(find.text(l10n.authCodeWrong(2)), findsOneWidget);
      await enterCode(tester, '111111');
      expect(find.text(l10n.authCodeWrong(1)), findsOneWidget);
      await enterCode(tester, '111111');
      expect(find.text(l10n.authCodeInvalidated), findsOneWidget);
      expect(
        tester.widget<DsOtpInput>(find.byType(DsOtpInput)).availability,
        DsFieldAvailability.disabled,
      );
      expect(find.text(l10n.authResend), findsOneWidget);
      expect(refreshUserCommands(flow.shell), 0);
    });

    testWidgets('an expired code asks for a new one', (tester) async {
      await openFlow(tester);
      await sendNumber(tester, const Locale('en'));
      final l10n = await l10nOf(const Locale('en'));
      await tester.pump(const Duration(minutes: 5, seconds: 1));
      await enterCode(tester, _goodCode);
      expect(find.text(l10n.authCodeExpired), findsOneWidget);
    });

    testWidgets('a number the account has verified already ends the flow '
        'as verified without a message', (tester) async {
      final flow = await openFlow(tester);
      await sendNumber(tester, const Locale('en'));
      // The account's phone was verified elsewhere meanwhile.
      await env.setViewer(_verified);
      await enterCode(tester, _goodCode);
      expect(await flow.result, isTrue);
    });

    testWidgets('resend: countdown for 60 s, then a new code; it loads on '
        'its own button, success and failure', (tester) async {
      await openFlow(tester);
      await sendNumber(tester, const Locale('en'));
      final resend = find.descendant(
        of: find.byType(AuthResendCountdown),
        matching: find.byType(DsButton),
      );
      expect(tester.widget<DsButton>(resend).onPressed, isNull);
      await tester.pump(const Duration(seconds: 61));
      await expectActionLoadsOnItsButton(
        tester,
        button: resend,
        operation: SamplePhoneVerificationDataSource.requestCodeOp,
        sample: sl<SamplePhoneVerificationDataSource>().behavior,
      );
      await tester.pump(const Duration(seconds: 61));
      await expectActionLoadsOnItsButton(
        tester,
        button: resend,
        operation: SamplePhoneVerificationDataSource.requestCodeOp,
        sample: sl<SamplePhoneVerificationDataSource>().behavior,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
    });

    testWidgets('Continue loads on its own button, success and failure', (
      tester,
    ) async {
      await openFlow(tester);
      await sendNumber(tester, const Locale('en'));
      final l10n = await l10nOf(const Locale('en'));
      sl<SamplePhoneVerificationDataSource>().behavior.failNext(
        SamplePhoneVerificationDataSource.verifyOp,
      );
      await enterCode(tester, _goodCode);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.authCodeSubmit),
        operation: SamplePhoneVerificationDataSource.verifyOp,
        sample: sl<SamplePhoneVerificationDataSource>().behavior,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.authCodeSubmit),
        operation: SamplePhoneVerificationDataSource.verifyOp,
        sample: sl<SamplePhoneVerificationDataSource>().behavior,
      );
    });
  });

  group('a number of another account', () {
    const ownerName = 'Aigerim';

    Future<({ClientTestRouter shell, Future<Object?> result})> reachLink(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      String name = ownerName,
      bool isDeleted = false,
      Size size = clientPhoneSize,
      double textScale = 1,
    }) async {
      final flow = await openFlow(
        tester,
        locale: locale,
        size: size,
        textScale: textScale,
      );
      sl<SampleAccounts>().seedOwnedPhone(
        phoneE164,
        displayName: name,
        isDeleted: isDeleted,
      );
      await sendNumber(tester, locale);
      await enterCode(tester, _goodCode);
      return flow;
    }

    Finder confirmButton(ClientAuthLocalizations l10n) =>
        buttonLabelled(l10n.phoneVerificationLinkConfirm);
    Finder cancelButton(ClientAuthLocalizations l10n) =>
        buttonLabelled(l10n.phoneVerificationLinkCancel);

    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('the link step names the existing account and offers '
          'Confirm and Cancel (${locale.languageCode})', (tester) async {
        await reachLink(tester, locale: locale);
        final l10n = await l10nOf(locale);
        expect(find.text(l10n.phoneVerificationLinkHeadline), findsOneWidget);
        expect(
          find.text(l10n.phoneVerificationLinkDescription(ownerName)),
          findsOneWidget,
        );
        expect(find.text(ownerName), findsOneWidget);
        expect(confirmButton(l10n), findsOneWidget);
        expect(cancelButton(l10n), findsOneWidget);
        // Nothing changes until the person confirms.
        expect(sl<ClientViewerSession>().viewer.phoneVerified, isFalse);
        expect(calls(SamplePhoneVerificationDataSource.confirmLinkOp), 0);
      });
    }

    testWidgets('a deleted account is shown as "Deleted user"', (
      tester,
    ) async {
      await reachLink(tester, isDeleted: true);
      final l10n = await l10nOf(const Locale('en'));
      expect(
        find.text(l10n.phoneVerificationLinkDeletedAccount),
        findsWidgets,
      );
      expect(find.text(ownerName), findsNothing);
    });

    testWidgets('Confirm signs in to that account, the flow pops true and '
        'the user is read again', (tester) async {
      final flow = await reachLink(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, confirmButton(l10n));
      expect(await flow.result, isTrue);
      expect(refreshUserCommands(flow.shell), 1);
      expect(server().confirmedLinks, hasLength(1));
      expect(sl<ClientViewerSession>().viewer.userId, 'user-other');
    });

    testWidgets('Cancel ends the flow as not verified and links nothing', (
      tester,
    ) async {
      final flow = await reachLink(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, cancelButton(l10n));
      expect(await flow.result, isFalse);
      expect(server().confirmedLinks, isEmpty);
      expect(calls(SamplePhoneVerificationDataSource.confirmLinkOp), 0);
      expect(refreshUserCommands(flow.shell), 0);
      expect(sl<ClientViewerSession>().viewer.phoneVerified, isFalse);
    });

    testWidgets('Confirm loads on its own button, success', (tester) async {
      await reachLink(tester);
      final l10n = await l10nOf(const Locale('en'));
      await expectActionLoadsOnItsButton(
        tester,
        button: confirmButton(l10n),
        operation: SamplePhoneVerificationDataSource.confirmLinkOp,
        sample: sl<SamplePhoneVerificationDataSource>().behavior,
      );
    });

    testWidgets('Confirm loads on its own button, failure; Cancel is '
        'disabled meanwhile and Confirm works again', (tester) async {
      await reachLink(tester);
      final l10n = await l10nOf(const Locale('en'));
      sl<SamplePhoneVerificationDataSource>().behavior.hold(
        SamplePhoneVerificationDataSource.confirmLinkOp,
      );
      await tester.tap(confirmButton(l10n));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<DsButton>(cancelButton(l10n)).onPressed, isNull);
      server().behavior
        ..failNext(
          SamplePhoneVerificationDataSource.confirmLinkOp,
        )
        ..release(SamplePhoneVerificationDataSource.confirmLinkOp);
      await settleClient(tester);
      expect(
        tester.widget<DsButton>(confirmButton(l10n)).onPressed,
        isNotNull,
      );
      expect(
        tester.widget<DsButton>(cancelButton(l10n)).onPressed,
        isNotNull,
      );
    });

    testWidgets('LINK_TOKEN_INVALID: the message and the verification '
        'starts again from the number', (tester) async {
      await reachLink(tester);
      final l10n = await l10nOf(const Locale('en'));
      sl<SamplePhoneVerificationDataSource>().behavior.failNext(
        SamplePhoneVerificationDataSource.confirmLinkOp,
        statusCode: 422,
        errorCode: 'LINK_TOKEN_INVALID',
      );
      await tapAndSettle(tester, confirmButton(l10n));
      expect(find.text(l10n.phoneVerificationLinkExpired), findsOneWidget);
      expect(find.byType(DsPhoneField), findsOneWidget);
      expect(find.text(l10n.phoneVerificationLinkHeadline), findsNothing);
    });

    testWidgets('ACCOUNT_LINK_NOT_ALLOWED: the message and the flow ends '
        'as not verified', (tester) async {
      final flow = await reachLink(tester);
      final l10n = await l10nOf(const Locale('en'));
      sl<SamplePhoneVerificationDataSource>().behavior.failNext(
        SamplePhoneVerificationDataSource.confirmLinkOp,
        statusCode: 409,
        errorCode: 'ACCOUNT_LINK_NOT_ALLOWED',
      );
      await tapAndSettle(tester, confirmButton(l10n));
      expect(await flow.result, isFalse);
      expect(find.text(l10n.phoneVerificationLinkNotAllowed), findsOneWidget);
    });

    testWidgets('PHONE_ALREADY_VERIFIED on confirm counts as verified', (
      tester,
    ) async {
      final flow = await reachLink(tester);
      final l10n = await l10nOf(const Locale('en'));
      sl<SamplePhoneVerificationDataSource>().behavior.failNext(
        SamplePhoneVerificationDataSource.confirmLinkOp,
        statusCode: 409,
        errorCode: 'PHONE_ALREADY_VERIFIED',
      );
      await tapAndSettle(tester, confirmButton(l10n));
      expect(await flow.result, isTrue);
    });
  });

  group('layout', () {
    testClientLayouts('the phone step', (tester, layout) async {
      await openFlow(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      expect(find.byType(DsPhoneField), findsOneWidget);
    });

    testClientLayouts('the code step with a wrong code', (
      tester,
      layout,
    ) async {
      await openFlow(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      await sendNumber(tester, layout.locale);
      await enterCode(tester, '111111');
      expect(find.byType(DsOtpInput), findsOneWidget);
    });

    testClientLayouts('the link step with a long name', (tester, layout) async {
      final l10n = await l10nOf(layout.locale);
      const name =
          'Айгерим Нұрсұлтанқызы Жақсыбекова-Оспанова Aigerim Nursultankyzy';
      env = await createAuthEnvironment(viewer: _unverified);
      final shell = await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: hostPath,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      unawaitedPush(shell);
      await settleClient(tester);
      sl<SampleAccounts>().seedOwnedPhone(phoneE164, displayName: name);
      await sendNumber(tester, layout.locale);
      await enterCode(tester, _goodCode);
      expect(find.text(l10n.phoneVerificationLinkHeadline), findsOneWidget);
    });
  });
}

void unawaitedPush(ClientTestRouter shell) {
  // The result of the flow is not needed here.
  // ignore: discarded_futures
  shell.root.pushPath<Object?>(phoneVerificationPath);
}
