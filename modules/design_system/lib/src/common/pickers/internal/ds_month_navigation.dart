import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/pickers/internal/ds_calendar_text.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_focus.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Month navigation` of the date pickers: Text IconButtons for the
/// previous and next month at the ends and the month label (`title/medium`
/// `On Surface`) centred between them, 48 high. A null callback disables
/// its arrow (the bound of the calendar). [showPrevious] / [showNext] false
/// leave an empty 48 slot instead (the inner sides of Two Months).
///
/// With [announcement] the label is a live region that reads it (the
/// visible month or months); without, the label is not announced on
/// change.
class DsMonthNavigation extends StatelessWidget {
  const DsMonthNavigation({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    this.showPrevious = true,
    this.showNext = true,
    this.announcement,
    this.onLabelTap,
    this.labelExpanded = false,
    super.key,
  });

  /// Makes the month label a button (it opens the years) with an expand
  /// arrow; null leaves it plain text.
  final VoidCallback? onLabelTap;

  /// Whether the years are open: the arrow points up.
  final bool labelExpanded;

  final DateTime month;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool showPrevious;
  final bool showNext;
  final String? announcement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.designL10n;
    final monthName = announcement ?? DsCalendarText.of(context).month(month);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final onLabelTap = this.onLabelTap;
    return Row(
      spacing: DsSpacing.spacing8,
      children: [
        if (showPrevious)
          DsIconButton(
            icon: rtl ? DsIcons.arrowForward : DsIcons.arrowBack,
            semanticLabel: l10n.pickerPreviousMonth,
            type: DsButtonType.text,
            onPressed: onPrevious,
          )
        else
          const SizedBox(width: DsSize.touchTargetMobile),
        Expanded(
          child: onLabelTap == null
              ? Semantics(
                  liveRegion: announcement != null,
                  label: announcement,
                  excludeSemantics: announcement != null,
                  child: _MonthLabel(month: month),
                )
              : Semantics(
                  button: true,
                  expanded: labelExpanded,
                  label: '$monthName, ${l10n.pickerChooseYear}',
                  excludeSemantics: true,
                  onTap: onLabelTap,
                  child: _MonthButton(
                    month: month,
                    expanded: labelExpanded,
                    onPressed: onLabelTap,
                  ),
                ),
        ),
        if (showNext)
          DsIconButton(
            icon: rtl ? DsIcons.arrowBack : DsIcons.arrowForward,
            semanticLabel: l10n.pickerNextMonth,
            type: DsButtonType.text,
            onPressed: onNext,
          )
        else
          const SizedBox(width: DsSize.touchTargetMobile),
      ],
    );
  }
}

class _MonthLabel extends StatelessWidget {
  const _MonthLabel({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    return Text(
      DsCalendarText.of(context).month(month),
      textAlign: TextAlign.center,
      style: context.dsText.titleMedium?.copyWith(
        color: context.dsColors.onSurface,
      ),
    );
  }
}

/// The month label as a button that opens the years: the label and an
/// expand arrow, 48 high, reachable with Tab and activated with Enter or
/// Space; the 2 dp `Primary` ring shows on keyboard focus.
class _MonthButton extends StatefulWidget {
  const _MonthButton({
    required this.month,
    required this.expanded,
    required this.onPressed,
  });

  final DateTime month;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  State<_MonthButton> createState() => _MonthButtonState();
}

class _MonthButtonState extends State<_MonthButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: DsShape.radiusMedium,
            border: Border.all(
              color: _focused
                  ? scheme.primary
                  : scheme.surface.withValues(alpha: 0),
              width: DsFocus.width,
            ),
          ),
          child: SizedBox(
            height: DsSize.touchTargetMobile,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(child: _MonthLabel(month: widget.month)),
                DsIcon(
                  widget.expanded ? DsIcons.expandLess : DsIcons.expandMore,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
