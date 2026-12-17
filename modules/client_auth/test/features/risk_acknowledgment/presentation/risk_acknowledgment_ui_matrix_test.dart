// The risk acknowledgment before the first join or the first publication
// (BRQ-01 S6, R6, R14, A21, A22, AC15; Story 104.1) on the real screen,
// bloc, use cases and repository; only the remote data source is a fake. The
// screen is pushed over a host page, as the app pushes it over the shell,
// and pops with true once accepted and with false when declined.
import 'package:brand/brand_config.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/features/risk_acknowledgment/data/api/risk_acknowledgment_api.dart'
    show UserAcknowledgmentType;
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

import '../../../support/auth_ui_support.dart';
import '../../../support/registration_ui_support.dart';

/// Who is asked: a signed-in account whose acknowledgment of a kind is
/// missing. A guest never reaches this screen (the auth wall comes first);
/// the server refuses it (401).
const _unacknowledged = ClientViewer.signedIn(
  participantRiskAcknowledged: false,
  organizerRiskAcknowledged: false,
);
const _acknowledged = ClientViewer.signedIn();

/// Words the acknowledgment never uses (BRQ-01 R14 and the product rule).
final _bannedWords = RegExp(
  r'\bsafe\b|\bsafety\b|\bverified\b|\bchecked\b|проверен|безопасн',
  caseSensitive: false,
);

void main() {
  FakeRiskAcknowledgmentRemoteDataSource server() =>
      sl<FakeRiskAcknowledgmentRemoteDataSource>();
  int calls(String op) => FakeCallControl.instance.calls(op);

  /// Opens the acknowledgment of [kind] over a host page, as the app does.
  Future<({ClientTestRouter shell, Future<Object?> result})> open(
    WidgetTester tester, {
    ClientViewer viewer = _unacknowledged,
    AcknowledgmentKind kind = AcknowledgmentKind.participant,
    Locale locale = const Locale('en'),
    Size size = clientPhoneSize,
    double textScale = 1,
    void Function()? beforeOpen,
  }) async {
    await createAuthEnvironment(viewer: viewer);
    beforeOpen?.call();
    final shell = await pumpClientRoutes(
      tester,
      routes: authUiRoutes,
      path: hostPath,
      locale: locale,
      size: size,
      textScale: textScale,
    );
    final result = shell.root.pushPath<Object?>(
      ClientAuthPaths.riskAcknowledgmentFor(kind.name),
    );
    await settleClient(tester);
    return (shell: shell, result: result);
  }

  Finder continueButton(ClientAuthLocalizations l10n) =>
      buttonLabelled(l10n.riskAckContinue);
  Finder declineButton(ClientAuthLocalizations l10n) =>
      buttonLabelled(l10n.riskAckDecline);
  Finder tickBox() => find.byType(DsCheckbox);

  /// The legal-document link with the wire [type].
  Finder linkOf(ClientAuthLocalizations l10n, String type) =>
      find.widgetWithText(
        DsLink,
        switch (type) {
          'terms_of_service' => l10n.registrationTermsLink,
          'community_rules' => l10n.riskAckCommunityRulesLink,
          _ => l10n.riskAckOrganizerTermsLink,
        },
      );

  group('what the screen shows', () {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      for (final kind in AcknowledgmentKind.values) {
        testWidgets('${kind.name} in ${locale.languageCode}', (tester) async {
          await open(tester, kind: kind, locale: locale);
          final l10n = await l10nOf(locale);
          expect(
            find.text(
              kind == AcknowledgmentKind.participant
                  ? l10n.riskAckTitle
                  : l10n.riskAckOrganizerTitle,
            ),
            findsOneWidget,
          );
          expect(find.text(l10n.riskAckHeadline), findsOneWidget);
          expect(
            find.text(
              kind == AcknowledgmentKind.participant
                  ? l10n.riskAckBody(BrandConfig.appName)
                  : l10n.riskAckOrganizerBody(BrandConfig.appName),
            ),
            findsOneWidget,
          );
          // The links of this kind, and no others.
          for (final type in const [
            'terms_of_service',
            'community_rules',
            'organizer_terms',
          ]) {
            final expected =
                type != 'organizer_terms' ||
                kind == AcknowledgmentKind.organizer;
            expect(
              linkOf(l10n, type),
              expected ? findsOneWidget : findsNothing,
              reason: '$type for ${kind.name} (BRQ-01 S6)',
            );
          }
          expect(continueButton(l10n), findsOneWidget);
          expect(declineButton(l10n), findsOneWidget);
        });
      }
    }

    for (final kind in AcknowledgmentKind.values) {
      testWidgets('the checkbox is required, never pre-ticked and never a '
          'switch; Continue waits for it (${kind.name}, R14, A21)', (
        tester,
      ) async {
        await open(tester, kind: kind);
        final l10n = await l10nOf(const Locale('en'));
        expect(tickBox(), findsOneWidget);
        expect(
          selectionOf(tester, tickBox()),
          DsCheckboxSelection.unchecked,
        );
        expect(find.byType(DsSwitch), findsNothing);
        expect(find.byType(Switch), findsNothing);
        expect(find.text(l10n.riskAckCheckboxLabel), findsOneWidget);
        expect(find.text(l10n.riskAckCheckboxDescription), findsOneWidget);
        expect(isEnabled(tester, continueButton(l10n)), isFalse);
        await tapAndSettle(tester, tickBox());
        expect(selectionOf(tester, tickBox()), DsCheckboxSelection.checked);
        expect(isEnabled(tester, continueButton(l10n)), isTrue);
        await tapAndSettle(tester, tickBox());
        expect(isEnabled(tester, continueButton(l10n)), isFalse);
      });
    }

    for (final locale in const [Locale('en'), Locale('ru'), Locale('kk')]) {
      for (final kind in AcknowledgmentKind.values) {
        testWidgets('the wording never says "safe", "verified" or "checked" '
            '(${kind.name}, ${locale.languageCode}, R14)', (tester) async {
          await open(tester, kind: kind, locale: locale);
          final texts = [
            for (final element in find.byType(Text).evaluate())
              (element.widget as Text).data ?? '',
          ];
          expect(texts, isNotEmpty);
          for (final text in texts) {
            expect(
              _bannedWords.hasMatch(text),
              isFalse,
              reason: '"$text" uses a word BRQ-01 R14 forbids',
            );
          }
        });
      }
    }

    testWidgets('the required documents are shown as links and sent with the '
        'acceptance (S6.2)', (tester) async {
      final flow = await open(
        tester,
        kind: AcknowledgmentKind.organizer,
        beforeOpen: () => server().requiredDocuments = const [
          (type: 'terms_of_service', version: '1.0'),
          (type: 'community_rules', version: '1.0'),
          (type: 'organizer_terms', version: '1.0'),
        ],
      );
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      await tapAndSettle(tester, continueButton(l10n));
      expect(await flow.result, isTrue);
      final request = server().acceptedRequests.single;
      expect(request.type, UserAcknowledgmentType.organizer);
      expect(request.accepted, isTrue);
      expect(
        [for (final document in request.documents) document.documentType],
        ['terms_of_service', 'community_rules', 'organizer_terms'],
      );
    });
  });

  group('the document links (S6.1)', () {
    for (final type in const [
      'terms_of_service',
      'community_rules',
      'organizer_terms',
    ]) {
      testWidgets('the $type link opens the document with its text', (
        tester,
      ) async {
        await open(tester, kind: AcknowledgmentKind.organizer);
        final l10n = await l10nOf(const Locale('en'));
        await tapAndSettle(tester, linkOf(l10n, type));
        expect(find.byType(DsBottomSheet<void>), findsOneWidget);
        expect(
          find.textContaining(
            FakeLegalDocumentTextRemoteDataSource.bodyOf(type, 'en'),
          ),
          findsOneWidget,
        );
      });
    }
  });

  group('who is asked (AC15, A22)', () {
    testWidgets('a current acknowledgment is not asked again: the screen '
        'closes with true and stores nothing (AC15)', (tester) async {
      final flow = await open(tester, viewer: _acknowledged);
      expect(await flow.result, isTrue);
      expect(find.byType(DsCheckbox), findsNothing);
      expect(calls(FakeRiskAcknowledgmentRemoteDataSource.acceptOp), 0);
    });

    testWidgets('only the missing kind is asked: a participant who has '
        'not acknowledged as organizer is not asked for the join', (
      tester,
    ) async {
      final flow = await open(
        tester,
        viewer: const ClientViewer.signedIn(organizerRiskAcknowledged: false),
      );
      expect(await flow.result, isTrue);
      expect(tickBox(), findsNothing);
    });

    testWidgets('...and is asked before the first publication', (
      tester,
    ) async {
      await open(
        tester,
        viewer: const ClientViewer.signedIn(organizerRiskAcknowledged: false),
        kind: AcknowledgmentKind.organizer,
      );
      expect(tickBox(), findsOneWidget);
    });

    testWidgets('a new document version asks again: the server says the '
        'acknowledgment is not current (A22)', (tester) async {
      // The viewer accepted version 1.0; the server now needs 2.0.
      final flow = await open(
        tester,
        beforeOpen: () => server().requiredDocuments = const [
          (type: 'terms_of_service', version: '2.0'),
          (type: 'community_rules', version: '1.0'),
        ],
      );
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      await tapAndSettle(tester, continueButton(l10n));
      expect(await flow.result, isTrue);
      expect(
        [
          for (final document in server().acceptedRequests.single.documents)
            '${document.documentType} ${document.version}',
        ],
        ['terms_of_service 2.0', 'community_rules 1.0'],
      );
    });

    testWidgets('a guest who gets here is refused by the server and sees '
        'the error state, never the acknowledgment (401)', (tester) async {
      await open(tester, viewer: ClientViewer.guest);
      final l10n = await l10nOf(const Locale('en'));
      expect(find.text(l10n.riskAckLoadErrorTitle), findsOneWidget);
      expect(tickBox(), findsNothing);
      expect(calls(FakeRiskAcknowledgmentRemoteDataSource.acceptOp), 0);
    });

    for (final viewer in [
      ClientViewer.suspended(reason: 'Spam', blockedUntil: suspendedUntil),
      const ClientViewer.banned(reason: 'Fraud'),
    ]) {
      testWidgets('a ${viewer.status.name} account that gets here is not '
          'asked to accept anything: the server refuses it', (tester) async {
        // BRQ-01 A19: a restricted account has the full-screen restricted
        // state, not the join flow; the server's answer is what shows.
        await open(
          tester,
          viewer: viewer.copyWith(
            participantRiskAcknowledged: false,
            organizerRiskAcknowledged: false,
          ),
          beforeOpen: () => FakeCallControl.instance.failNext(
            FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
            statusCode: 403,
            errorCode: 'ACCOUNT_RESTRICTED',
          ),
        );
        final l10n = await l10nOf(const Locale('en'));
        expect(find.text(l10n.riskAckLoadErrorTitle), findsOneWidget);
        expect(tickBox(), findsNothing);
      });
    }
  });

  group('accepting', () {
    testWidgets('ticking and Continue stores the acknowledgment, the screen '
        'pops true and the viewer is acknowledged (S6.3)', (tester) async {
      final flow = await open(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      await tapAndSettle(tester, continueButton(l10n));
      expect(await flow.result, isTrue);
      expect(server().acceptedRequests, hasLength(1));
      expect(
        sl<ClientViewerSession>().viewer.participantRiskAcknowledged,
        isTrue,
      );
      // The organizer acknowledgment is a separate one.
      expect(
        sl<ClientViewerSession>().viewer.organizerRiskAcknowledged,
        isFalse,
      );
    });

    testWidgets('Continue loads on its own button: success', (tester) async {
      await open(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      await expectActionLoadsOnItsButton(
        tester,
        button: continueButton(l10n),
        operation: FakeRiskAcknowledgmentRemoteDataSource.acceptOp,
      );
    });

    testWidgets('Continue loads on its own button: failure; the box stays '
        'ticked and the person can try again', (tester) async {
      await open(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      await expectActionLoadsOnItsButton(
        tester,
        button: continueButton(l10n),
        operation: FakeRiskAcknowledgmentRemoteDataSource.acceptOp,
        failWith: (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
      );
      expect(find.text(l10n.riskAckSaveFailed), findsOneWidget);
      expect(selectionOf(tester, tickBox()), DsCheckboxSelection.checked);
      expect(isEnabled(tester, continueButton(l10n)), isTrue);
      // The message does not hide the buttons.
      expectSnackbarClearOf(tester, continueButton(l10n));
      expectSnackbarClearOf(tester, declineButton(l10n));
    });

    testWidgets('while it is stored the box and Not now are disabled and a '
        'second tap sends nothing', (tester) async {
      final flow = await open(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      FakeCallControl.instance.hold(
        FakeRiskAcknowledgmentRemoteDataSource.acceptOp,
      );
      await tester.tap(continueButton(l10n));
      await tester.pump(const Duration(milliseconds: 50));
      expect(isEnabled(tester, declineButton(l10n)), isFalse);
      expect(
        tester.widget<DsCheckbox>(tickBox()).availability,
        DsFieldAvailability.disabled,
      );
      await tester.tap(continueButton(l10n), warnIfMissed: false);
      await tester.pump();
      expect(calls(FakeRiskAcknowledgmentRemoteDataSource.acceptOp), 1);
      FakeCallControl.instance.release(
        FakeRiskAcknowledgmentRemoteDataSource.acceptOp,
      );
      await settleClient(tester);
      expect(await flow.result, isTrue);
    });

    testWidgets('a refused document set reloads the versions and unticks the '
        'box (DOCUMENT_VERSION_NOT_CURRENT)', (tester) async {
      await open(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      final reads = calls(FakeRiskAcknowledgmentRemoteDataSource.getStateOp);
      FakeCallControl.instance.failNext(
        FakeRiskAcknowledgmentRemoteDataSource.acceptOp,
        statusCode: 409,
        errorCode: 'DOCUMENT_VERSION_NOT_CURRENT',
      );
      await tapAndSettle(tester, continueButton(l10n));
      expect(
        calls(FakeRiskAcknowledgmentRemoteDataSource.getStateOp),
        greaterThan(reads),
      );
      expect(selectionOf(tester, tickBox()), DsCheckboxSelection.unchecked);
      expect(isEnabled(tester, continueButton(l10n)), isFalse);
    });
  });

  group('declining (A21)', () {
    testWidgets('Not now pops false and changes nothing', (tester) async {
      final flow = await open(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, declineButton(l10n));
      expect(await flow.result, isFalse);
      expect(calls(FakeRiskAcknowledgmentRemoteDataSource.acceptOp), 0);
      expect(
        sl<ClientViewerSession>().viewer.participantRiskAcknowledged,
        isFalse,
      );
    });

    testWidgets('Not now after ticking the box still changes nothing', (
      tester,
    ) async {
      final flow = await open(tester);
      final l10n = await l10nOf(const Locale('en'));
      await tapAndSettle(tester, tickBox());
      await tapAndSettle(tester, declineButton(l10n));
      expect(await flow.result, isFalse);
      expect(server().acceptedRequests, isEmpty);
    });

    testWidgets('the app bar Back declines the same way', (tester) async {
      final flow = await open(tester);
      await tapAndSettle(tester, await appBarBackButton(const Locale('en')));
      expect(await flow.result, isFalse);
      expect(server().acceptedRequests, isEmpty);
    });

    testWidgets('the system back gesture declines too', (tester) async {
      final flow = await open(tester);
      await tester.binding.handlePopRoute();
      await settleClient(tester);
      expect(await flow.result, isFalse);
      expect(server().acceptedRequests, isEmpty);
    });
  });

  group('loading the state', () {
    testWidgets('while it is read: a loading state and no checkbox', (
      tester,
    ) async {
      await open(
        tester,
        beforeOpen: () => FakeCallControl.instance.hold(
          FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
        ),
      );
      final l10n = await l10nOf(const Locale('en'));
      expect(find.text(l10n.riskAckLoadingTitle), findsOneWidget);
      expect(tickBox(), findsNothing);
      FakeCallControl.instance.release(
        FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
      );
      await settleClient(tester);
      expect(tickBox(), findsOneWidget);
    });

    for (final offline in [true, false]) {
      testWidgets('a ${offline ? 'offline' : 'server'} failure: the error '
          'state with Retry and no checkbox; Retry shows the screen', (
        tester,
      ) async {
        await open(
          tester,
          beforeOpen: () => offline
              ? FakeCallControl.instance.failNextOffline(
                  FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
                )
              : FakeCallControl.instance.failNext(
                  FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
                ),
        );
        final l10n = await l10nOf(const Locale('en'));
        expect(find.text(l10n.riskAckLoadErrorTitle), findsOneWidget);
        expect(tickBox(), findsNothing);
        await tapAndSettle(tester, buttonLabelled(l10n.registrationRetry));
        expect(tickBox(), findsOneWidget);
      });
    }

    for (final failure in [
      null,
      (statusCode: 500, errorCode: 'INTERNAL_ERROR'),
    ]) {
      testWidgets('Retry loads on its own button: '
          '${failure == null ? 'success' : 'failure'}', (tester) async {
        await open(
          tester,
          beforeOpen: () => FakeCallControl.instance.failNext(
            FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
          ),
        );
        final l10n = await l10nOf(const Locale('en'));
        await expectActionLoadsOnItsButton(
          tester,
          button: buttonLabelled(l10n.registrationRetry),
          operation: FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
          failWith: failure,
        );
      });
    }

    testWidgets('the screen can still be closed from the error state', (
      tester,
    ) async {
      final flow = await open(
        tester,
        beforeOpen: () => FakeCallControl.instance.failNext(
          FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
        ),
      );
      await tapAndSettle(tester, await appBarBackButton(const Locale('en')));
      expect(await flow.result, isFalse);
    });
  });

  group('the gate before the first join or publication (R6, A21, AC15)', () {
    /// What the shell is asked to show for [viewer] and [kind], and the
    /// answer the gate gives, with the person's answers [phone] and [ack].
    Future<
      ({
        bool? cleared,
        int phonePrompts,
        List<AcknowledgmentKind> acknowledgments,
      })
    >
    gate(
      WidgetTester tester,
      ClientViewer viewer,
      AcknowledgmentKind kind, {
      bool? phone = true,
      bool? ack = true,
    }) async {
      await createAuthEnvironment(viewer: viewer);
      final shell = await pumpClientRoutes(
        tester,
        routes: authUiRoutes,
        path: hostPath,
      );
      shell
        ..phoneVerificationAnswer = phone
        ..riskAcknowledgmentAnswer = ack;
      bool? cleared;
      // The gate waits for the shell's answers on the fake clock.
      final done = shell.beforeFirstJoinGate
          .ensure(kind)
          .then(
            (result) => cleared = result.fold((_) => null, (value) => value),
          );
      await settleClient(tester);
      await done;
      return (
        cleared: cleared,
        phonePrompts: shell.phoneVerificationPrompts,
        acknowledgments: shell.riskAcknowledgmentPrompts,
      );
    }

    testWidgets('everything done: no prompt at all (AC15)', (tester) async {
      final result = await gate(
        tester,
        _acknowledged,
        AcknowledgmentKind.participant,
      );
      expect(result.cleared, isTrue);
      expect(result.phonePrompts, 0);
      expect(result.acknowledgments, isEmpty);
    });

    testWidgets('phone not verified: the phone first, then the '
        'acknowledgment (R6)', (tester) async {
      final result = await gate(
        tester,
        const ClientViewer.signedIn(
          phoneVerified: false,
          participantRiskAcknowledged: false,
        ),
        AcknowledgmentKind.participant,
      );
      expect(result.phonePrompts, 1);
      expect(result.acknowledgments, [AcknowledgmentKind.participant]);
      expect(result.cleared, isTrue);
    });

    testWidgets('backing out of the phone verification ends the gate: no '
        'acknowledgment is shown', (tester) async {
      final result = await gate(
        tester,
        const ClientViewer.signedIn(
          phoneVerified: false,
          participantRiskAcknowledged: false,
        ),
        AcknowledgmentKind.participant,
        phone: false,
      );
      expect(result.cleared, isFalse);
      expect(result.acknowledgments, isEmpty);
    });

    testWidgets('acknowledgment missing: it is shown for the kind asked, '
        'declining ends the gate (A21)', (tester) async {
      final result = await gate(
        tester,
        _unacknowledged,
        AcknowledgmentKind.organizer,
        ack: false,
      );
      expect(result.phonePrompts, 0);
      expect(result.acknowledgments, [AcknowledgmentKind.organizer]);
      expect(result.cleared, isFalse);
    });

    testWidgets('only the missing kind is asked', (tester) async {
      final result = await gate(
        tester,
        const ClientViewer.signedIn(organizerRiskAcknowledged: false),
        AcknowledgmentKind.participant,
      );
      expect(result.acknowledgments, isEmpty);
      expect(result.cleared, isTrue);
    });
  });

  group('layout', () {
    for (final kind in AcknowledgmentKind.values) {
      testClientLayouts('the ${kind.name} acknowledgment', (
        tester,
        layout,
      ) async {
        await open(
          tester,
          kind: kind,
          locale: layout.locale,
          size: layout.size,
          textScale: layout.textScale,
        );
        expect(tickBox(), findsOneWidget);
        await tapAndSettle(tester, tickBox());
      });
    }

    testClientLayouts('the error state', (tester, layout) async {
      await open(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
        beforeOpen: () => FakeCallControl.instance.failNextOffline(
          FakeRiskAcknowledgmentRemoteDataSource.getStateOp,
        ),
      );
      final l10n = await l10nOf(layout.locale);
      expect(find.text(l10n.riskAckLoadErrorTitle), findsOneWidget);
    });

    testClientLayouts('the save-failed message over the buttons', (
      tester,
      layout,
    ) async {
      await open(
        tester,
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      final l10n = await l10nOf(layout.locale);
      await tapAndSettle(tester, tickBox());
      FakeCallControl.instance.failNext(
        FakeRiskAcknowledgmentRemoteDataSource.acceptOp,
      );
      await tapAndSettle(tester, continueButton(l10n));
      expect(find.text(l10n.riskAckSaveFailed), findsOneWidget);
    });
  });
}
