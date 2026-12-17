import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks the screen on [tester] against the automated accessibility
/// guidelines of NFR-06: tap targets of at least 48 × 48, a label on every
/// tappable node, and text contrast of 4.5:1 (3:1 for large text).
///
/// Call it after the screen has settled; it turns semantics on itself.
Future<void> expectAccessibilityGuidelines(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  try {
    // Builds the semantics tree for the current frame.
    await tester.pump();
    await expectLater(tester, meetsGuideline(const _DsTapTargetGuideline()));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  } finally {
    handle.dispose();
  }
}

/// [androidTapTargetGuideline] (48 × 48), except for text inputs.
///
/// The node of a text input covers only its line of text, while the whole
/// `DsFieldControl` around it (48 high on mobile) takes the tap that
/// focuses it, so the finger target meets the guideline.
class _DsTapTargetGuideline extends MinimumTapTargetGuideline {
  const _DsTapTargetGuideline()
    : super(
        size: const Size.square(48),
        link: 'https://support.google.com/accessibility/android/answer/7101858',
      );

  @override
  bool shouldSkipNode(SemanticsNode node) =>
      node.getSemanticsData().flagsCollection.isTextField ||
      super.shouldSkipNode(node);
}
