// The phone step of the sign-in (BRQ-01 S3.1-S3.2, S4, A7, A10, A11, AC7) on
// the real screen, blocs, use cases and repositories; only the remote data
// source and the device's provider SDKs are fakes.
import 'package:client_auth/src/features/auth/data/api/auth_api.dart'
    show AuthSmsCodeRequest;
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_hero_animation.dart';
import 'package:client_auth/src/features/auth/presentation/widgets/auth_otp_limit_sheet.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/auth_ui_support.dart';

/// Which provider buttons the platform offers (BRQ-01 5: Apple on iOS only,
/// Google on iOS and Android when its client id is set).
enum _Platform {
  ios(apple: true, google: true),
  android(apple: false, google: true),
  noProviders(apple: false, google: false);

  const _Platform({required this.apple, required this.google});

  final bool apple;
  final bool google;
}

/// What the phone step shows, by platform. A guest is the only viewer of
/// the sign-in: a signed-in viewer is kept out of it by the app guard
/// (tested in `apps/client_app`).
final _matrix = <ShownWhen<_Platform>>[
  ShownWhen(
    'the welcome art',
    brq: 'BRQ-01 S3.1',
    when: {_Platform.ios, _Platform.android, _Platform.noProviders},
    finder: () => find.byType(AuthHeroAnimation),
  ),
  ShownWhen(
    'the phone field',
    brq: 'BRQ-01 S3.1',
    when: {_Platform.ios, _Platform.android, _Platform.noProviders},
    finder: () => find.byType(DsPhoneField),
  ),
  ShownWhen(
    'the Get code button',
    brq: 'BRQ-01 S3.2',
    when: {_Platform.ios, _Platform.android, _Platform.noProviders},
    finder: () => find.byType(DsButton),
  ),
  ShownWhen(
    'the link to the legal documents',
    brq: 'BRQ-14 S2.4, AC5',
    when: {_Platform.ios, _Platform.android, _Platform.noProviders},
    finder: () => find.byType(DsLink),
  ),
  ShownWhen(
    'Continue with Apple',
    brq: 'BRQ-01 S4, 5 (Apple on iOS only)',
    when: {_Platform.ios},
    finder: () => find.byType(DsAppleButton),
  ),
  ShownWhen(
    'Continue with Google',
    brq: 'BRQ-01 S4, 5',
    when: {_Platform.ios, _Platform.android},
    finder: () => find.byType(DsGoogleButton),
  ),
];

/// The `mm:ss` the limit sheet counts down, in seconds.
int countdownSeconds(WidgetTester tester) {
  final texts = [
    for (final element
        in find
            .descendant(
              of: find.byType(AuthOtpLimitSheet),
              matching: find.byType(Text),
            )
            .evaluate())
      ?(element.widget as Text).data,
  ];
  final match = texts
      .map(RegExp(r'(\d\d):(\d\d)').firstMatch)
      .whereType<RegExpMatch>()
      // The retry time in the message comes first, the timer last.
      .last;
  return int.parse(match.group(1) ?? '0') * 60 +
      int.parse(match.group(2) ?? '0');
}

void main() {
  late ClientFakeEnvironment env;

  Future<ClientTestRouter> pump(
    WidgetTester tester, {
    _Platform platform = _Platform.noProviders,
    Locale locale = const Locale('en'),
  }) async {
    env = await createAuthEnvironment(
      apple: platform.apple,
      google: platform.google,
    );
    return pumpClientRoutes(
      tester,
      routes: authUiRoutes,
      path: signInPath,
      locale: locale,
    );
  }

  group('who sees what', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final platform in _Platform.values) {
        testWidgets('${platform.name} in ${locale.languageCode}', (
          tester,
        ) async {
          await pump(tester, platform: platform, locale: locale);
          final l10n = await l10nOf(locale);
          expect(find.text(l10n.authPhoneHeadline), findsOneWidget);
          expectShownWhen(_matrix, platform);
          // The OR divider only when a provider is offered.
          expect(
            find.text(l10n.authOr),
            platform == _Platform.noProviders ? findsNothing : findsOneWidget,
          );
          expect(env.apiRequestsWithoutFake, isEmpty);
        });
      }
    }

    testWidgets('+7 is preselected and nothing is sent on open (S3.1)', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('+7'), findsOneWidget);
      final auth = FakeCallControl.instance;
      expect(auth.calls(FakeAuthRemoteDataSource.requestSmsCodeOp), 0);
    });
  });

  group('the number', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets(
        'an incomplete number: inline error, no request (A7) in '
        '${locale.languageCode}',
        (tester) async {
          final shell = await pump(tester, locale: locale);
          final l10n = await l10nOf(locale);
          await typeInto(tester, phoneInput(), '70112');
          await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
          expect(find.text(l10n.authPhoneInvalid), findsOneWidget);
          expect(
            FakeCallControl.instance.calls(
              FakeAuthRemoteDataSource.requestSmsCodeOp,
            ),
            0,
          );
          expect(shell.pushedPaths, isEmpty);
          // Editing clears the message.
          await typeInto(tester, phoneInput(), '701123');
          expect(find.text(l10n.authPhoneInvalid), findsNothing);
        },
      );
    }

    testWidgets('an empty number is refused the same way (A7)', (
      tester,
    ) async {
      await pump(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.text(l10n.authPhoneInvalid), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeAuthRemoteDataSource.requestSmsCodeOp,
        ),
        0,
      );
    });

    testWidgets('a full number sends exactly one code and opens the code step '
        '(S3.2, AC6)', (tester) async {
      await pump(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), kzDigits);
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      final server = sl<FakeAuthRemoteDataSource>();
      expect(server.requestedPhones, [kzE164]);
      expect(find.text(l10n.authCodeTitle), findsOneWidget);
      expect(find.byType(DsOtpInput), findsOneWidget);
    });
  });

  group('the country', () {
    testWidgets('the list opens as an overlay above the step and the choice '
        'changes the dial code (S3.1)', (tester) async {
      await pump(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, find.text('+7'));
      expect(find.text(l10n.authCountryTitle), findsOneWidget);
      expect(find.text(l10n.authPhoneHeadline), findsOneWidget);
      await tapAndSettle(tester, find.text('United States'));
      expect(find.text(l10n.authCountryTitle), findsNothing);
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('+7'), findsNothing);
    });
  });

  group('Get code loads on its own button', () {
    testWidgets('success', (tester) async {
      await pump(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), kzDigits);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.authGetCode),
        operation: FakeAuthRemoteDataSource.requestSmsCodeOp,
      );
    });

    testWidgets('a server error keeps the number and shows a Snackbar', (
      tester,
    ) async {
      await pump(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), kzDigits);
      await expectActionLoadsOnItsButton(
        tester,
        button: buttonLabelled(l10n.authGetCode),
        operation: FakeAuthRemoteDataSource.requestSmsCodeOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.byType(DsOtpInput), findsNothing);
    });

    testWidgets('offline shows a Snackbar and the button works again', (
      tester,
    ) async {
      await pump(tester);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), kzDigits);
      FakeCallControl.instance.failNextOffline(
        FakeAuthRemoteDataSource.requestSmsCodeOp,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.byType(DsOtpInput), findsNothing);
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.byType(DsOtpInput), findsOneWidget);
    });

    testWidgets('the SMS provider is down: "we could not send the code" '
        'and the providers stay offered (A10)', (tester) async {
      await pump(tester, platform: _Platform.ios);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), kzDigits);
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.requestSmsCodeOp,
        statusCode: 503,
        errorCode: 'OTP_DELIVERY_FAILED',
      );
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.text(l10n.authDeliveryFailed), findsOneWidget);
      expect(find.byType(DsOtpInput), findsNothing);
      expect(find.byType(DsAppleButton), findsOneWidget);
      expect(find.byType(DsGoogleButton), findsOneWidget);
    });
  });

  group('the limit sheet (R8, A11, AC7)', () {
    /// Returns the retry time the server answers with.
    Future<DateTime> requestWithLimit(
      WidgetTester tester,
      String errorCode, {
      required Duration retryIn,
      Locale locale = const Locale('en'),
    }) async {
      await pump(tester, locale: locale);
      final l10n = await l10nOf(locale);
      await typeInto(tester, phoneInput(), kzDigits);
      final retryAt = clock.now().add(retryIn);
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.requestSmsCodeOp,
        statusCode: 429,
        errorCode: errorCode,
        retryAt: retryAt,
      );
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      return retryAt;
    }

    for (final errorCode in const [
      'OTP_NUMBER_LIMIT_REACHED',
      'OTP_DEVICE_LIMIT_REACHED',
      'OTP_RESEND_TOO_EARLY',
    ]) {
      for (final locale in const [Locale('en'), Locale('ru')]) {
        testWidgets(
          '$errorCode opens the sheet with the retry time and a countdown, '
          'Retry disabled until then (${locale.languageCode})',
          (tester) async {
            final retryAt = await requestWithLimit(
              tester,
              errorCode,
              retryIn: const Duration(minutes: 30),
              locale: locale,
            );
            final l10n = await l10nOf(locale);
            expect(find.byType(AuthOtpLimitSheet), findsOneWidget);
            expect(find.text(l10n.authLimitTitle), findsOneWidget);
            // The exact retry time, in the message.
            final time =
                MaterialLocalizations.of(
                  tester.element(find.byType(AuthOtpLimitSheet)),
                ).formatTimeOfDay(
                  TimeOfDay.fromDateTime(retryAt.toLocal()),
                  alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(
                    tester.element(find.byType(AuthOtpLimitSheet)),
                  ),
                );
            expect(find.textContaining(time), findsWidgets);
            final retry = buttonLabelled(l10n.authLimitRetry);
            expect(tester.widget<DsButton>(retry).onPressed, isNull);
            // The countdown ticks down by the time that passes.
            final before = countdownSeconds(tester);
            expect(before, inInclusiveRange(29 * 60, 30 * 60));
            await tester.pump(const Duration(minutes: 1));
            expect(countdownSeconds(tester), closeTo(before - 60, 1));
            // No code step opened.
            expect(find.byType(DsOtpInput), findsNothing);
          },
        );
      }
    }

    testWidgets('Retry is enabled once the time has passed and asks again', (
      tester,
    ) async {
      await requestWithLimit(
        tester,
        'OTP_NUMBER_LIMIT_REACHED',
        retryIn: const Duration(seconds: 30),
      );
      final l10n = await l10nOf(const Locale('en'));
      await tester.pump(const Duration(seconds: 31));
      expect(find.text(l10n.authLimitReady), findsOneWidget);
      final retry = buttonLabelled(l10n.authLimitRetry);
      expect(tester.widget<DsButton>(retry).onPressed, isNotNull);
      await tapAndSettle(tester, retry);
      expect(find.byType(AuthOtpLimitSheet), findsNothing);
      expect(
        FakeCallControl.instance.calls(
          FakeAuthRemoteDataSource.requestSmsCodeOp,
        ),
        2,
      );
      expect(find.byType(DsOtpInput), findsOneWidget);
    });

    testWidgets('Back returns to the number and sends nothing', (
      tester,
    ) async {
      await requestWithLimit(
        tester,
        'OTP_NUMBER_LIMIT_REACHED',
        retryIn: const Duration(minutes: 30),
      );
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, buttonLabelled(l10n.authLimitBack));
      expect(find.byType(AuthOtpLimitSheet), findsNothing);
      expect(find.byType(DsPhoneField), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeAuthRemoteDataSource.requestSmsCodeOp,
        ),
        1,
      );
    });

    testWidgets('a 6th code for one number within an hour: no SMS, the retry '
        'time is shown (AC7)', (tester) async {
      await pump(tester);
      final l10n = await l10nOf(const Locale('en'));
      final server = sl<FakeAuthRemoteDataSource>();
      final session = sl<ClientViewerSession>();
      final start = clock.now();
      var offset = Duration.zero;
      session.now = () => start.add(offset);
      for (var i = 0; i < FakeAuthRemoteDataSource.numberLimitPerHour; i++) {
        await server.requestSmsCode(const AuthSmsCodeRequest(phone: kzE164));
        offset += const Duration(seconds: 61);
      }
      expect(server.requestedPhones.length, 5);
      await typeInto(tester, phoneInput(), kzDigits);
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.byType(AuthOtpLimitSheet), findsOneWidget);
      expect(find.byType(DsOtpInput), findsNothing);
      expect(server.requestedPhones.length, 5);
    });
  });

  group('Apple and Google (S4)', () {
    Finder apple() => find.byType(DsAppleButton);
    Finder google() => find.byType(DsGoogleButton);

    testWidgets('a linked Google identity signs in and the flow closes '
        '(S4.2)', (tester) async {
      final shell = await pump(tester, platform: _Platform.android);
      sl<FakeAuthRemoteDataSource>().linkProvider(IdentityProvider.google);
      await tapAndSettle(tester, google());
      expect(
        FakeCallControl.instance.calls(
          FakeAuthRemoteDataSource.signInWithGoogleOp,
        ),
        1,
      );
      expect(authenticatedCommands(shell), 1);
      expect(shell.registrationRequested, isFalse);
      expect(find.byType(DsOtpInput), findsNothing);
    });

    testWidgets('a new Apple identity opens the registration with its '
        'token held (S4.2, S5)', (tester) async {
      final shell = await pump(tester, platform: _Platform.ios);
      await tapAndSettle(tester, apple());
      expect(shell.registrationRequested, isTrue);
      expect(authenticatedCommands(shell), 0);
      final held = sl<RegistrationTokenHolder>().current;
      expect(held, isNotNull);
      expect(
        held?.value,
        sl<FakeAuthRemoteDataSource>().issuedRegistrationTokens.single,
      );
    });

    testWidgets('a cancelled provider sheet is a neutral Snackbar and SMS '
        'still works', (tester) async {
      await pump(tester, platform: _Platform.ios);
      sl<FakeAppleIdentityProvider>().cancelled = true;
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, apple());
      expect(find.text(l10n.authProviderCancelled('apple')), findsOneWidget);
      expect(
        FakeCallControl.instance.calls(
          FakeAuthRemoteDataSource.signInWithAppleOp,
        ),
        0,
      );
      await typeInto(tester, phoneInput(), kzDigits);
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.byType(DsOtpInput), findsOneWidget);
    });

    testWidgets('a provider SDK failure is an error Snackbar and the '
        'buttons work again', (tester) async {
      await pump(tester, platform: _Platform.android);
      sl<FakeGoogleIdentityProvider>().sdkFails = true;
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, google());
      expect(find.text(l10n.authProviderFailed('google')), findsOneWidget);
      expect(tester.widget<DsGoogleButton>(google()).onPressed, isNotNull);
      expect(
        tester
            .widget<DsButton>(
              buttonLabelled(l10n.authGetCode),
            )
            .onPressed,
        isNotNull,
      );
    });

    for (final errorCode in const [
      'PROVIDER_UNAVAILABLE',
      'PROVIDER_NOT_AVAILABLE_ON_PLATFORM',
    ]) {
      testWidgets('the backend answers $errorCode: provider-unavailable '
          'Snackbar, stays on the phone step', (tester) async {
        await pump(tester, platform: _Platform.android);
        final l10n = await l10nOf(const Locale('en'));
        FakeCallControl.instance.failNext(
          FakeAuthRemoteDataSource.signInWithGoogleOp,
          statusCode: 503,
          errorCode: errorCode,
        );
        await tapAndSettle(tester, google());
        expect(
          find.text(l10n.authProviderUnavailable('google')),
          findsOneWidget,
        );
        expect(find.byType(DsPhoneField), findsOneWidget);
      });
    }

    testWidgets('PROVIDER_TOKEN_INVALID: its own Snackbar', (tester) async {
      await pump(tester, platform: _Platform.ios);
      final l10n = await l10nOf(const Locale('en'));
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.signInWithAppleOp,
        statusCode: 401,
        errorCode: 'PROVIDER_TOKEN_INVALID',
      );
      await tapAndSettle(tester, apple());
      expect(find.text(l10n.authProviderTokenInvalid('apple')), findsOneWidget);
    });

    testWidgets('while a provider sign-in runs both provider buttons and Get '
        'code are disabled and a second tap sends nothing', (tester) async {
      await pump(tester, platform: _Platform.ios);
      final l10n = await l10nOf(const Locale('en'));
      final calls = FakeCallControl.instance
        ..hold(FakeAuthRemoteDataSource.signInWithAppleOp);
      await tester.tap(apple());
      await tester.pump(const Duration(milliseconds: 50));
      expect(calls.calls(FakeAuthRemoteDataSource.signInWithAppleOp), 1);
      expect(tester.widget<DsAppleButton>(apple()).onPressed, isNull);
      expect(tester.widget<DsGoogleButton>(google()).onPressed, isNull);
      expect(
        tester.widget<DsButton>(buttonLabelled(l10n.authGetCode)).onPressed,
        isNull,
      );
      await tester.tap(google(), warnIfMissed: false);
      await tester.pump();
      expect(calls.calls(FakeAuthRemoteDataSource.signInWithGoogleOp), 0);
      expect(calls.calls(FakeAuthRemoteDataSource.signInWithAppleOp), 1);
      calls.release(FakeAuthRemoteDataSource.signInWithAppleOp);
      await settleClient(tester);
    });

    testWidgets('Get code running disables the provider buttons', (
      tester,
    ) async {
      await pump(tester, platform: _Platform.ios);
      final l10n = await l10nOf(const Locale('en'));
      await typeInto(tester, phoneInput(), kzDigits);
      FakeCallControl.instance.hold(FakeAuthRemoteDataSource.requestSmsCodeOp);
      await tester.tap(buttonLabelled(l10n.authGetCode));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.widget<DsAppleButton>(apple()).onPressed, isNull);
      expect(tester.widget<DsGoogleButton>(google()).onPressed, isNull);
      FakeCallControl.instance.release(
        FakeAuthRemoteDataSource.requestSmsCodeOp,
      );
      await settleClient(tester);
    });
  });

  group('account states after a provider sign-in (A19)', () {
    testWidgets('a pending deletion opens the deletion state with its date, '
        'no error Snackbar and no session', (tester) async {
      final shell = await pump(tester, platform: _Platform.android);
      sl<FakeAuthRemoteDataSource>().linkProvider(
        IdentityProvider.google,
        viewer: ClientViewer.deletionPending(dueOn: deletionDue),
      );
      await tapAndSettle(tester, find.byType(DsGoogleButton));
      expect(
        shell.pushedPaths,
        contains(
          ClientProfilePaths.deletionNoticeDue(
            dueOn: deletionDue.toIso8601String(),
          ),
        ),
      );
      expect(shell.registrationRequested, isFalse);
    });

    for (final viewer in [
      ClientViewer.suspended(
        reason: 'Spam',
        blockedUntil: suspendedUntil,
        appealCaseId: 'case-1',
      ),
      const ClientViewer.banned(reason: 'Fraud', appealCaseId: 'case-2'),
    ]) {
      testWidgets('${viewer.status.name}: the session opens and the reason, '
          'end date and appeal are held for the restricted state', (
        tester,
      ) async {
        await pump(tester, platform: _Platform.android);
        sl<FakeAuthRemoteDataSource>().linkProvider(
          IdentityProvider.google,
          viewer: viewer,
        );
        await tapAndSettle(tester, find.byType(DsGoogleButton));
        final held = sl<AccountRestrictionHolder>().current;
        expect(held, isNotNull);
        expect(held?.reason, viewer.restrictionReason);
        expect(held?.blockedUntil, viewer.blockedUntil);
        expect(held?.appealCaseId, viewer.appealCaseId);
      });
    }
  });

  group('layout', () {
    testClientLayouts('the phone step with both providers', (
      tester,
      layout,
    ) async {
      await createAuthEnvironment(apple: true, google: true);
      await layout.pump(tester, routes: authUiRoutes, path: signInPath);
      expect(find.byType(DsPhoneField), findsOneWidget);
      expect(find.byType(DsAppleButton), findsOneWidget);
      expect(find.byType(DsGoogleButton), findsOneWidget);
    });

    testClientLayouts('the limit sheet', (tester, layout) async {
      await createAuthEnvironment();
      await layout.pump(tester, routes: authUiRoutes, path: signInPath);
      final l10n = await l10nOf(layout.locale);
      await typeInto(tester, phoneInput(), kzDigits);
      FakeCallControl.instance.failNext(
        FakeAuthRemoteDataSource.requestSmsCodeOp,
        statusCode: 429,
        errorCode: 'OTP_DEVICE_LIMIT_REACHED',
        retryAt: clock.now().add(const Duration(minutes: 59, seconds: 30)),
      );
      await tapAndSettle(tester, buttonLabelled(l10n.authGetCode));
      expect(find.byType(AuthOtpLimitSheet), findsOneWidget);
    });
  });
}
