import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps [child] at a readable width on a wide window: up to [maxWidth],
/// centred horizontally in the space left over. On a phone, which is
/// narrower than [maxWidth], it changes nothing.
///
/// The default is a page's width (`DsSize.pageMaxWidth`, 640);
/// [DsContentWidth.form] keeps a form or a single column of text at
/// `DsSize.contentFormMaxWidth` (480). It takes the height its parent
/// gives, so it can wrap a scroll view: the scroll view stays as wide as
/// the window (it scrolls from its edges) when [child] is placed inside it
/// instead.
class DsContentWidth extends StatelessWidget {
  const DsContentWidth({
    required this.child,
    this.maxWidth = DsSize.pageMaxWidth,
    super.key,
  });

  /// A form or a single column of text.
  const DsContentWidth.form({required this.child, super.key})
    : maxWidth = DsSize.contentFormMaxWidth;

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
