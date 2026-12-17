import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an action inside an outlined container of [width], so hug and
/// fill behaviour can be checked by eye: hugging actions keep their content
/// width, filling actions reach both edges.
class ActionStage extends StatelessWidget {
  const ActionStage({required this.width, required this.child, super.key});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.all(DsSpacing.spacing24),
    child: Align(
      alignment: Alignment.topLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: context.dsColors.outlineVariant),
        ),
        child: SizedBox(
          width: width,
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: child,
          ),
        ),
      ),
    ),
  );
}
