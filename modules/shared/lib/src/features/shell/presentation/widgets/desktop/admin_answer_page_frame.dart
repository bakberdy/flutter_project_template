import 'package:flutter/widgets.dart';

/// Places a full-window `DsAnswerPage` of the Web Admin: the page stays
/// in the middle of the window with its actions right under the text.
/// On a phone the same page keeps its actions at the bottom edge, which in
/// a desktop window is far from the text they belong to.
class AdminAnswerPageFrame extends StatelessWidget {
  const AdminAnswerPageFrame({required this.child, super.key});

  /// A `DsAnswerPage`.
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    // An answer page without a height bound is as tall as its content.
    child: SingleChildScrollView(
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}
