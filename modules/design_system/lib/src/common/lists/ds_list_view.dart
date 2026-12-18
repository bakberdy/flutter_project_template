import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ListView`: list groups in a column, 16 from the edges and 24
/// apart. It hugs its content; place it in the caller's scroll view, which
/// also adds the safe-area and floating-navigation insets.
class DsListView extends StatelessWidget {
  const DsListView({required this.groups, super.key});

  /// Usually `DsListGroup`s.
  final List<Widget> groups;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(DsSpacing.spacing16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) const SizedBox(height: DsSpacing.spacing24),
          groups[i],
        ],
      ],
    ),
  );
}
