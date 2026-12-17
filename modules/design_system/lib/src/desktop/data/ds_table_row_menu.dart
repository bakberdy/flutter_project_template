import 'dart:async';

import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/overlays/ds_menu.dart';
import 'package:design_system/src/common/overlays/ds_menu_item.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/widgets.dart';

/// `Desktop/TableRowMenu`: the actions of one `DsTable` row behind a
/// `More Vert` icon button (`Shared/IconButton` Text, Small) that opens a
/// `Shared/Menu` under it, at its end edge. For a row with more than two
/// actions; pass it to `DsTableCell.actions`.
///
/// The menu closes before the chosen action runs, and focus returns to the
/// button. Destructive items come last, `separated` from the others; the
/// caller confirms an irreversible one. While [loading] the button shows
/// the progress of the action that was chosen and ignores taps. Without
/// [items] it draws nothing, so a role that can do nothing sees no button.
class DsTableRowMenu extends StatelessWidget {
  const DsTableRowMenu({
    required this.semanticLabel,
    required this.items,
    this.loading = false,
    super.key,
  });

  /// Accessible name of the button; names the row, for example "Actions for
  /// Dana T.".
  final String semanticLabel;

  final List<DsMenuItem> items;

  /// An action of the row is running.
  final bool loading;

  @override
  Widget build(BuildContext context) => items.isEmpty
      ? const SizedBox.shrink()
      // The menu is anchored to the button, not to the table cell.
      : Builder(
          builder: (anchor) => DsIconButton(
            icon: DsIcons.moreVert,
            type: DsButtonType.text,
            size: DsButtonSize.small,
            semanticLabel: semanticLabel,
            loading: loading,
            onPressed: () => unawaited(
              DsMenu.show(anchor, items: items, alignEnd: true),
            ),
          ),
        );
}
