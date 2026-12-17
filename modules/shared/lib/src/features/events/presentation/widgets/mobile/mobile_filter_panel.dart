import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_actions.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_column.dart';
import 'package:shared/src/common/presentation/widgets/internal/panel_header.dart';

/// `Product/Mobile/FilterPanel`: the filter sheet of the feed and search
/// (BRQ-03 S3).
///
/// Column gap 16: the header ([title] `title/large`, optional [subtitle]
/// `body/small`, Close), the [content] slot (`EventFilterContent`) and
/// the actions under a 1 dp `Outline Variant` line: `Button/Primary`
/// Medium [applyLabel] — the caller's live «Показать 12 встреч» (BRQ-03 S3
/// step 2, decision F8) — over `Button/Outlined` Medium [resetLabel]
/// («Сбросить», clears all); gap 8. A null [onReset] or [onApply] disables its
/// button; Close ([onClose]) is always there.
///
/// No own surface or side padding: it is the slot of
/// `DsBottomSheet(size: expanded, scrollable: false, showClose: false)`,
/// which gives the `Surface`, the handle and the 16 sides (decision F9).
/// With a height bound the content scrolls between the fixed header and
/// actions. The active-filter count on the feed's filter button and the
/// removable chips are the screen's (decision F4).
class MobileFilterPanel extends StatelessWidget {
  const MobileFilterPanel({
    required this.title,
    required this.content,
    required this.resetLabel,
    required this.onReset,
    required this.applyLabel,
    required this.onApply,
    required this.onClose,
    this.subtitle,
    super.key,
  }) : assert(title != '', 'The panel needs a title'),
       assert(
         resetLabel != '' && applyLabel != '',
         'Reset and Apply need labels',
       );

  /// For example «Фильтры».
  final String title;

  /// Optional line under the title; null or empty hides it.
  final String? subtitle;
  final Widget content;
  final String resetLabel;
  final VoidCallback? onReset;
  final String applyLabel;
  final VoidCallback? onApply;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => PanelColumn(
    gap: DsSpacing.spacing16,
    header: [
      PanelHeader(
        title: title,
        subtitle: subtitle,
        titleStyle: context.dsText.titleLarge,
        onClose: onClose,
      ),
    ],
    body: content,
    footer: PanelActions(
      secondaryLabel: resetLabel,
      onSecondary: onReset,
      primaryLabel: applyLabel,
      onPrimary: onApply,
      stacked: true,
      divided: true,
    ),
  );
}
