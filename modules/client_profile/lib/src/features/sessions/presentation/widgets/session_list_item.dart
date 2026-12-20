import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:material_ui/material_ui.dart';

/// One session in the devices `DsListGroup`: a static row with the device
/// and the last activity; swiping reveals the revoke action, which a screen
/// reader offers as a custom action.
class SessionListItem extends StatelessWidget implements DsGroupedRow {
  const SessionListItem({
    required this.title,
    required this.subtitle,
    super.key,
    this.onRevoke,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onRevoke;

  @override
  bool get hasLeading => false;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.25,
        children: [
          CustomSlidableAction(
            onPressed: onRevoke == null ? null : (_) => onRevoke?.call(),
            backgroundColor: context.dsColors.error,
            foregroundColor: context.dsColors.onError,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DsIcon(DsIcons.close, color: context.dsColors.onError),
                const SizedBox(height: DsSpacing.spacing4),
                Text(
                  context.l10n.revokeSession,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      // The swipe is hidden from screen readers: the row offers the same
      // action from its actions menu.
      child: MergeSemantics(
        child: Semantics(
          customSemanticsActions: {
            CustomSemanticsAction(label: context.l10n.revokeSession): ?onRevoke,
          },
          child: DsSettingsRow(
            title: title,
            description: subtitle,
            accessory: DsSettingsAccessory.none,
          ),
        ),
      ),
    );
  }
}
