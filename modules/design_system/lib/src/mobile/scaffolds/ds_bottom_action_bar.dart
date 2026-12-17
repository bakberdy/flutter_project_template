import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/mobile/scaffolds/ds_bottom_action.dart';
import 'package:material_ui/material_ui.dart';

/// `Mobile/BottomActionBar` of page `03 — Base · Mobile`: the sticky
/// actions at the bottom of a screen, for `Scaffold.bottomNavigationBar`.
///
/// `Surface` with a 1 dp `Outline Variant` line on top; actions padding
/// 12 · 16, gap 8, Medium buttons filling the width. Figma `Layout`:
/// Single when there is no [secondary]; otherwise Row (an Outlined
/// secondary and the Primary sharing the width equally) or, with
/// [stacked], Stacked (Primary above a Text secondary) — Figma advises
/// Stacked when a label is longer than about 14 characters.
///
/// Figma `Show Safe Area` ([safeArea]): the bottom safe area is kept under
/// the actions; while the keyboard is open the bar sits on the keyboard and
/// the safe area goes. Nothing animates (Figma: no appearance motion
/// under reduced motion).
class DsBottomActionBar extends StatelessWidget {
  const DsBottomActionBar({
    required this.primary,
    this.secondary,
    this.stacked = false,
    this.safeArea = true,
    super.key,
  });

  /// Figma `Primary Action` (`Shared/Button/Primary`).
  final DsBottomAction primary;

  /// Figma `Secondary Action`: `Shared/Button/Outlined` in a row,
  /// `Shared/Button/Text` when [stacked]; null is Layout Single.
  final DsBottomAction? secondary;

  /// Figma `Layout=Stacked` instead of `Row` when there is a [secondary].
  final bool stacked;

  /// Figma `Show Safe Area`: keeps the bottom safe area under the actions.
  /// Off when the bar sits above something that already keeps it.
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final secondary = this.secondary;
    final primaryButton = DsButton(
      label: primary.label,
      onPressed: primary.onPressed,
      loading: primary.loading,
    );
    final Widget actions;
    if (secondary == null) {
      actions = primaryButton;
    } else if (stacked) {
      actions = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing8,
        children: [
          primaryButton,
          DsButton(
            label: secondary.label,
            type: DsButtonType.text,
            onPressed: secondary.onPressed,
            loading: secondary.loading,
          ),
        ],
      );
    } else {
      actions = Row(
        spacing: DsSpacing.spacing8,
        children: [
          Expanded(
            child: DsButton(
              label: secondary.label,
              type: DsButtonType.outlined,
              onPressed: secondary.onPressed,
              loading: secondary.loading,
            ),
          ),
          Expanded(child: primaryButton),
        ],
      );
    }

    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Material(
        color: colors.surface,
        shape: Border(
          top: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
        child: SafeArea(
          top: false,
          // On the keyboard the safe area goes (Figma).
          bottom: safeArea && keyboard == 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DsSpacing.spacing16,
              DsSpacing.spacing12 + DsSize.strokeDefault,
              DsSpacing.spacing16,
              DsSpacing.spacing12,
            ),
            child: actions,
          ),
        ),
      ),
    );
  }
}
