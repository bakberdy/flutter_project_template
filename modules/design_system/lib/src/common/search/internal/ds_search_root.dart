import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// The width rule of the search components: they fill the width their
/// parent gives (Figma `FILL`) and hug their height. Without a width bound
/// (for example in a `Row` without `Expanded`) they take the Figma default
/// field width of 320.
class DsSearchRoot extends StatelessWidget {
  const DsSearchRoot({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LimitedBox(
    maxWidth: DsSize.fieldDefaultWidth,
    child: SizedBox(width: double.infinity, child: child),
  );
}
