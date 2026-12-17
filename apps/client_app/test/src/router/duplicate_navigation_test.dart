// The route guard never stacks a page on itself: a second navigation to the
// route on top of the stack, or to one approved in the same frame, is
// refused (a double tap on a card opens one page).
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

import '../../support/path_navigation_harness.dart';

void main() {
  final documentD1 = ClientPreferencesPaths.legalDocumentOf(
    documentType: 'privacy_policy',
    documentId: 'd1',
  );
  final documentD2 = ClientPreferencesPaths.legalDocumentOf(
    documentType: 'privacy_policy',
    documentId: 'd2',
  );

  test('the page on top is not opened again', () async {
    final harness = PathNavigationHarness(signedIn: true);

    expect(await harness.navigate(documentD1), isTrue);
    await harness.endFrame();
    expect(await harness.navigate(documentD1), isFalse);
  });

  test('a second navigation in the same frame is refused', () async {
    final harness = PathNavigationHarness(signedIn: true);
    expect(await harness.navigate(documentD1), isTrue);
    // The stack does not show the first push yet.
    harness.openRoutes.clear();

    expect(await harness.navigate(documentD1), isFalse);

    // A frame later, with the page gone, it opens again.
    await harness.endFrame();
    expect(await harness.navigate(documentD1), isTrue);
  });

  test('another document, or the same one under another page, opens', () async {
    final harness = PathNavigationHarness(signedIn: true);

    expect(await harness.navigate(documentD1), isTrue);
    await harness.endFrame();
    expect(
      await harness.navigate(documentD2),
      isTrue,
    );
    await harness.endFrame();
    expect(await harness.navigate(documentD1), isTrue);
  });

  test('a guest is refused once for a double tap on a closed path', () async {
    final harness = PathNavigationHarness();

    expect(await harness.navigate(ClientNotificationsPaths.settings), isFalse);
    expect(await harness.navigate(ClientNotificationsPaths.settings), isFalse);
    await harness.endFrame();

    // One sign-in, not two.
    expect(
      harness.pushedPaths.where((path) => path == ClientAuthPaths.signIn),
      hasLength(1),
    );
  });
}
