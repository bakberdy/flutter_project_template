import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/overlays/ds_menu.dart';
import 'package:design_system/src/common/overlays/ds_menu_item.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/SplitButton`: a Primary main action that fills the row, a 4 dp
/// gap and a round Primary menu button.
///
/// The menu button opens a `Shared/Menu` of [menuItems] with
/// `DsMenu.show` (Figma `Menu=Open`): a popover under the button from
/// 840 dp window width, a bottom sheet below it. While the menu is open the
/// menu button is announced as expanded; when it closes, focus returns to
/// the menu button. Needs a bounded width, like any fill component.
class DsSplitButton extends StatefulWidget {
  const DsSplitButton({
    required this.label,
    required this.menuSemanticLabel,
    required this.onPressed,
    required this.menuItems,
    this.menuTitle,
    this.loading = false,
    super.key,
  }) : assert(menuItems.length > 0, 'A SplitButton needs menu items');

  /// Label of the main action.
  final String label;

  /// Localized accessible name of the menu button.
  final String menuSemanticLabel;

  /// Main action. Null is `Availability=Disabled`: both parts are
  /// disabled (Figma has no half-disabled SplitButton).
  final VoidCallback? onPressed;

  /// Rows of the menu.
  final List<DsMenuItem> menuItems;

  /// Figma `Title` of the menu; null hides it.
  final String? menuTitle;

  /// Figma `Async=Loading`: the main part shows the spinner and the menu
  /// part is disabled.
  final bool loading;

  @override
  State<DsSplitButton> createState() => _DsSplitButtonState();
}

class _DsSplitButtonState extends State<DsSplitButton> {
  final FocusNode _menuFocus = FocusNode();
  bool _menuOpen = false;

  @override
  void dispose() {
    _menuFocus.dispose();
    super.dispose();
  }

  Future<void> _openMenu(BuildContext anchorContext) async {
    // A second tap while the menu is opening or open does nothing.
    if (_menuOpen) return;
    setState(() => _menuOpen = true);
    await DsMenu.show(
      anchorContext,
      items: widget.menuItems,
      title: widget.menuTitle,
    );
    if (!mounted) return;
    setState(() => _menuOpen = false);
    // Back to the button that opened the menu.
    _menuFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.loading;
    return Row(
      spacing: DsSpacing.spacing4,
      children: [
        Expanded(
          child: DsButton(
            label: widget.label,
            onPressed: widget.onPressed,
            loading: widget.loading,
          ),
        ),
        MergeSemantics(
          child: Semantics(
            expanded: _menuOpen,
            child: Builder(
              builder: (anchorContext) => DsIconButton(
                // The Figma component draws Arrow Forward in every variant.
                icon: DsIcons.arrowForward,
                semanticLabel: widget.menuSemanticLabel,
                focusNode: _menuFocus,
                // Stays enabled while the menu is open so focus can return.
                onPressed: enabled ? () => _openMenu(anchorContext) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
