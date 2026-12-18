import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/internal/ds_cell_action_scope.dart';
import 'package:design_system/src/common/search/ds_search_bar.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/widgets.dart';

/// The top of a full-screen search: the [bar] takes the width that the
/// Cancel button leaves. Cancel closes the search; with large text it takes at
/// most half of the width, so the field stays usable.
class DsSearchHeader extends StatelessWidget {
  const DsSearchHeader({
    required this.bar,
    required this.cancelLabel,
    required this.onCancel,
    super.key,
  });

  final DsSearchBar bar;
  final String cancelLabel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: DsSpacing.spacing16,
      top: DsSpacing.spacing8,
      end: DsSpacing.spacing8,
      bottom: DsSpacing.spacing8,
    ),
    child: LayoutBuilder(
      builder: (context, constraints) => Row(
        spacing: DsSpacing.spacing4,
        children: [
          Expanded(child: bar),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
            child: DsCellActionScope(
              child: DsButton(
                label: cancelLabel,
                type: DsButtonType.text,
                expand: false,
                onPressed: onCancel,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
