import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/actions/internal/ds_action_spinner.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/ds_field_input.dart';
import 'package:design_system/src/common/inputs/internal/ds_field_owner.dart';
import 'package:design_system/src/common/inputs/internal/ds_filter_scope.dart';
import 'package:design_system/src/common/search/internal/ds_search_control.dart';
import 'package:design_system/src/common/search/internal/ds_search_panel_scope.dart';
import 'package:design_system/src/common/search/internal/ds_search_root.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/icons/ds_icon.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:design_system/src/foundation/theme/ds_desktop_theme.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/SearchBar` of page `01 — Base · Shared`: the search field.
///
/// Fills the width of its parent and hugs its height: a `Surface Container`
/// pill at least 48 high, padding 4 · 16, gap 12, with a 20 dp search icon
/// and one line of `body/large` text. Figma `Value` Empty/Filled follows the
/// text; `Interaction` (hover, focus) is runtime state.
///
/// While filled and enabled, a 48 dp clear button sits at the end (end
/// padding 4); it empties the text, calls [onChanged] with `''` and
/// [onCleared], and keeps the focus. While [loading] (Figma
/// `Async=Loading`) the 20 dp spinner takes its place. With [enabled] false
/// (Figma `Availability=Disabled`) the bar is drawn at the disabled opacity
/// and ignores input.
///
/// Suggestions, recent searches and empty or error states are shown by
/// `DsSearchQuickResults`, composed with the bar by `DsSearchPanel`.
class DsSearchBar extends StatefulWidget {
  const DsSearchBar({
    required this.placeholder,
    this.semanticLabel,
    this.controller,
    this.focusNode,
    this.loading = false,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction = TextInputAction.search,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    super.key,
  });

  /// Figma `Placeholder`, shown while the query is empty.
  final String placeholder;

  /// Accessible name of the text input; [placeholder] when null.
  final String? semanticLabel;

  /// Holds the Figma `Query`.
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Figma `Async=Loading`.
  final bool loading;

  /// Figma `Availability`.
  final bool enabled;

  final bool autofocus;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;

  /// Called with the query when the user presses Enter or the keyboard's
  /// search action.
  final ValueChanged<String>? onSubmitted;

  /// Called after the clear button emptied the text.
  final VoidCallback? onCleared;

  @override
  State<DsSearchBar> createState() => _DsSearchBarState();
}

class _DsSearchBarState extends State<DsSearchBar>
    with DsFieldOwner<DsSearchBar> {
  @override
  TextEditingController? get widgetController => widget.controller;

  @override
  FocusNode? get widgetFocusNode => widget.focusNode;

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    final enabled = widget.enabled;
    final loading = widget.loading;
    final showClear = enabled && !loading && controller.text.isNotEmpty;

    // Around the text only: the 48 clear button must not make the bar higher
    // when it appears.
    final verticalPadding =
        DsDesktopTheme.of(context) || DsFilterScope.of(context)
        ? DsSpacing.spacing0
        : DsSpacing.spacing4;
    final bar = DsSearchRoot(
      child: DsSearchControl(
        focusNode: focusNode,
        enabled: enabled,
        padding: EdgeInsetsDirectional.only(
          start: DsSpacing.spacing16,
          end: showClear ? DsSpacing.spacing4 : DsSpacing.spacing16,
        ),
        child: Row(
          spacing: DsSpacing.spacing12,
          children: [
            DsIcon(
              DsIcons.search,
              size: DsSpacing.spacing20,
              color: colors.onSurfaceVariant,
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: verticalPadding),
                child: DsFieldInput(
                  controller: controller,
                  focusNode: focusNode,
                  availability: enabled
                      ? DsFieldAvailability.enabled
                      : DsFieldAvailability.disabled,
                  label: widget.semanticLabel ?? widget.placeholder,
                  inputColor: colors.onSurface,
                  placeholderColor: colors.onSurfaceVariant,
                  placeholder: widget.placeholder,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  keyboardType: TextInputType.text,
                  textInputAction: widget.textInputAction,
                  autofocus: widget.autofocus,
                  // Inside a panel: whether its results are showing.
                  expanded: DsSearchPanelScope.maybeOf(context)?.expanded,
                ),
              ),
            ),
            if (loading)
              Semantics(
                container: true,
                liveRegion: true,
                label: DesignSystemLocalizations.of(context).actionLoading,
                child: SizedBox.square(
                  dimension: DsSize.icon,
                  child: Center(
                    child: DsActionSpinner(color: colors.onSurfaceVariant),
                  ),
                ),
              ),
            if (showClear)
              DsIconButton(
                icon: DsIcons.close,
                type: DsButtonType.text,
                semanticLabel: DesignSystemLocalizations.of(
                  context,
                ).searchClear,
                onPressed: _clear,
              ),
          ],
        ),
      ),
    );

    return enabled
        ? bar
        : Opacity(opacity: DsState.disabledContent, child: bar);
  }
}
