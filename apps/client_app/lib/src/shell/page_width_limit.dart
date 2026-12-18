import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the pages at [DsSize.pageMaxWidth] and centers them, so on a tablet
/// the screens do not stretch edge to edge; the sides take the page color.
class PageWidthLimit extends StatelessWidget {
  const PageWidthLimit({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Align(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DsSize.pageMaxWidth),
        child: child,
      ),
    ),
  );
}
