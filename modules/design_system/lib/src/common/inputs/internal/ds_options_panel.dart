import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_option_row.dart';
import 'package:design_system/src/common/inputs/internal/ds_option_status.dart';
import 'package:design_system/src/common/inputs/selection/ds_select_option.dart';
import 'package:design_system/src/common/lists/ds_settings_row.dart';
import 'package:design_system/src/common/search/ds_search_bar.dart';
import 'package:design_system/src/common/selection/ds_checkbox.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// What an open list shows, kept up to date by its field while the list is
/// open (the overlay route does not rebuild with the field): the options,
/// the caller's chosen values and, for a remote search, its status.
typedef DsOptionsSnapshot<T extends Object> = ({
  List<DsSelectOption<T>> options,
  List<T> selected,
  DsOptionStatusKind? status,
  String? statusText,
});

/// The list a picker row or a MultiSelect opens (Figma `Dropdown`: a
/// `Shared/Menu` Type=Selection in a popover; `Mobile/BottomSheet` with
/// the Sheet menu; for MultiSelect `Shared/Checkbox` rows). It scrolls in
/// its popover or sheet.
///
/// Single choice ([multiple] false): a tap calls [onChosen]. Multiple: a
/// checkbox per option; each change calls [onToggled] with the caller's
/// values updated — values that are not among the options are kept (first,
/// in their order), the others follow in option order. The rows always
/// show the [source]'s chosen values.
///
/// With [searchPlaceholder] a `DsSearchBar` above the rows filters
/// them: by label (case-insensitive, contains), or, when [onQueryChanged]
/// is given, by the caller, who updates [source] (loading and error show
/// the status text). [emptyText] says that nothing matches. [sheet] uses
/// the 56 dp rows of the bottom sheet.
class DsOptionsPanel<T extends Object> extends StatefulWidget {
  const DsOptionsPanel({
    required this.source,
    required this.multiple,
    required this.sheet,
    this.onChosen,
    this.onToggled,
    this.onQueryChanged,
    this.searchPlaceholder,
    this.emptyText,
    super.key,
  }) : assert(
         searchPlaceholder == null || emptyText != null,
         'A searchable list needs an emptyText',
       );

  final ValueListenable<DsOptionsSnapshot<T>> source;
  final bool multiple;
  final bool sheet;
  final ValueChanged<T>? onChosen;
  final ValueChanged<List<T>>? onToggled;
  final ValueChanged<String>? onQueryChanged;
  final String? searchPlaceholder;
  final String? emptyText;

  @override
  State<DsOptionsPanel<T>> createState() => _DsOptionsPanelState<T>();
}

class _DsOptionsPanelState<T extends Object> extends State<DsOptionsPanel<T>> {
  String _query = '';

  List<DsSelectOption<T>> _visible(List<DsSelectOption<T>> options) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty || widget.onQueryChanged != null) return options;
    return [
      for (final option in options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
  }

  void _search(String query) {
    setState(() => _query = query);
    widget.onQueryChanged?.call(query);
  }

  void _toggle(DsOptionsSnapshot<T> snapshot, T value, bool chosen) {
    final known = {for (final option in snapshot.options) option.value};
    final next = {...snapshot.selected};
    if (chosen) {
      next.add(value);
    } else {
      next.remove(value);
    }
    widget.onToggled?.call(
      List.unmodifiable([
        for (final value in snapshot.selected)
          if (!known.contains(value)) value,
        for (final option in snapshot.options)
          if (next.contains(option.value)) option.value,
      ]),
    );
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<DsOptionsSnapshot<T>>(
        valueListenable: widget.source,
        builder: (context, snapshot, _) {
          final search = widget.searchPlaceholder;
          final empty = widget.emptyText;
          final visible = _visible(snapshot.options);
          final sheet = widget.sheet;
          final selected = snapshot.selected;
          final status = snapshot.status;
          final statusText = snapshot.statusText;
          final rowPadding = EdgeInsets.symmetric(
            horizontal: sheet ? DsSpacing.spacing16 : DsSpacing.spacing8,
          );

          return FocusTraversalGroup(
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: sheet ? DsSpacing.spacing0 : DsSpacing.spacing8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: sheet ? DsSpacing.spacing0 : DsSpacing.spacing4,
                children: [
                  if (search != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: rowPadding.left,
                        right: rowPadding.right,
                        bottom: DsSpacing.spacing8,
                      ),
                      child: DsSearchBar(
                        placeholder: search,
                        loading: status == DsOptionStatusKind.loading,
                        onChanged: _search,
                        onCleared: () => _search(''),
                      ),
                    ),
                  if (status != null && statusText != null)
                    DsOptionStatus(kind: status, text: statusText)
                  else if (visible.isEmpty && empty != null)
                    DsOptionStatus(
                      kind: DsOptionStatusKind.empty,
                      text: empty,
                    )
                  else if (widget.multiple)
                    for (final option in visible)
                      Padding(
                        padding: rowPadding,
                        child: DsCheckbox(
                          label: option.label,
                          description: option.description,
                          selection: selected.contains(option.value)
                              ? DsCheckboxSelection.checked
                              : DsCheckboxSelection.unchecked,
                          availability: option.enabled
                              ? DsFieldAvailability.enabled
                              : DsFieldAvailability.disabled,
                          onChanged: (chosen) =>
                              _toggle(snapshot, option.value, chosen),
                        ),
                      )
                  else if (sheet)
                    for (final option in visible)
                      DsSettingsRow(
                        title: option.label,
                        description: option.description,
                        accessory: DsSettingsAccessory.check,
                        selected: selected.contains(option.value),
                        enabled: option.enabled,
                        onTap: () => widget.onChosen?.call(option.value),
                      )
                  else
                    for (final option in visible)
                      Padding(
                        padding: rowPadding,
                        child: DsOptionRow(
                          label: option.label,
                          description: option.description,
                          selected: selected.contains(option.value),
                          enabled: option.enabled,
                          onTap: () => widget.onChosen?.call(option.value),
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      );
}
