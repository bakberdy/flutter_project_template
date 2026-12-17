import 'package:client_attendance/client_attendance.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_safety/client_safety.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  late PathNavigationHarness harness;

  setUp(() => harness = PathNavigationHarness());

  group('chat path (BRQ-09 AC3; Story 109.1)', () {
    test('resolves to the chat with the event id intact', () {
      final match = harness.match(ClientChatsPaths.chatOf('e-1'));

      expect(match.name, ChatRoute.name);
      expect(match.params.getString('eventId'), 'e-1');
    });

    test('a signed-in user opens the chat', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(ClientChatsPaths.chatOf('e-1'));

      expect(opened, isTrue);
      expect(harness.written, isEmpty);
      expect(harness.signInPushed, isFalse);
    });

    test('a guest is signed in with the pending open_chat, written '
        'first', () async {
      final opened = await harness.navigate(ClientChatsPaths.chatOf('e-1'));

      expect(opened, isFalse);
      expect(harness.written, [
        const PendingAction(type: PendingAction.openChatType, eventId: 'e-1'),
      ]);
      expect(harness.signInPushedAtWrite, [false]);
      expect(harness.signInPushed, isTrue);
    });
  });

  group('report path (BRQ-11; BRQ-01 R18)', () {
    final reportPath = ClientSafetyPaths.reportOf(
      kind: ReportTargetKind.user.name,
      targetId: 'u-3',
      subject: 'Rude & late',
      authorId: 'u-4',
      authorName: 'Aida',
    );

    test('resolves to the report form with the query intact', () {
      final match = harness.match(reportPath);

      expect(match.name, ReportFormRoute.name);
      expect(match.queryParams.optString('kind'), ReportTargetKind.user.name);
      expect(match.queryParams.optString('targetId'), 'u-3');
      expect(match.queryParams.optString('subject'), 'Rude & late');
      expect(match.queryParams.optString('authorId'), 'u-4');
      expect(match.queryParams.optString('authorName'), 'Aida');
    });

    test('a signed-in user opens the report form', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(reportPath);

      expect(opened, isTrue);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });

    test('a guest meets the complaint channel with the query kept', () async {
      final opened = await harness.navigate(reportPath);

      expect(opened, isFalse);
      verify(
        () => harness.stack.pushPath<Object?>(
          ClientSafetyPaths.guestComplaintOf(
            kind: ReportTargetKind.user.name,
            targetId: 'u-3',
            subject: 'Rude & late',
            authorId: 'u-4',
            authorName: 'Aida',
          ),
        ),
      ).called(1);
      expect(harness.signInPushed, isFalse);
    });

    test(
      'a guest report without a target falls back to the platform',
      () async {
        await harness.navigate(
          ClientSafetyPaths.reportOf(kind: ReportTargetKind.platform.name),
        );

        verify(
          () => harness.stack.pushPath<Object?>(
            ClientSafetyPaths.guestComplaintOf(
              kind: ReportTargetKind.platform.name,
            ),
          ),
        ).called(1);
      },
    );

    test('the complaint channel is open to a guest', () async {
      final path = ClientSafetyPaths.guestComplaintOf(
        kind: ReportTargetKind.event.name,
        targetId: 'e-1',
      );

      final match = harness.match(path);
      final opened = await harness.navigate(path);

      expect(match.name, GuestComplaintRoute.name);
      expect(match.queryParams.optString('targetId'), 'e-1');
      expect(opened, isTrue);
    });
  });

  group('block path (BRQ-11)', () {
    final blockPath = ClientSafetyPaths.blockOf(
      userId: 'u-3',
      name: 'Aida K.',
      avatarUrl: 'https://cdn.example/a.png',
    );

    test('resolves to the confirmation with the arguments intact', () {
      final match = harness.match(blockPath);

      expect(match.name, BlockConfirmationRoute.name);
      expect(match.params.getString('userId'), 'u-3');
      expect(match.queryParams.optString('name'), 'Aida K.');
      expect(
        match.queryParams.optString('avatarUrl'),
        'https://cdn.example/a.png',
      );
    });

    test('a signed-in user opens the confirmation', () async {
      harness.signedIn = true;

      final opened = await harness.navigate(blockPath);

      expect(opened, isTrue);
      expect(harness.signInPushed, isFalse);
    });

    test('a guest is signed in first, with nothing pending', () async {
      final opened = await harness.navigate(blockPath);

      expect(opened, isFalse);
      expect(harness.written, isEmpty);
      expect(harness.signInPushed, isTrue);
    });
  });

  group('scanner path (BRQ-08; Story 108.2)', () {
    test('resolves to the scanner with the event id intact', () {
      final match = harness.match(ClientAttendancePaths.scannerOf('e-1'));

      expect(match.name, ScannerRoute.name);
      expect(match.params.getString('eventId'), 'e-1');
    });

    test('a signed-in user opens the scanner', () async {
      harness.signedIn = true;

      expect(
        await harness.navigate(ClientAttendancePaths.scannerOf('e-1')),
        isTrue,
      );
    });

    test('a guest is blocked, with no sign-in and nothing pending', () async {
      final opened = await harness.navigate(
        ClientAttendancePaths.scannerOf('e-1'),
      );

      expect(opened, isFalse);
      expect(harness.written, isEmpty);
      expect(harness.signInPushed, isFalse);
      verifyNever(() => harness.stack.pushPath<Object?>(any()));
    });
  });
}
