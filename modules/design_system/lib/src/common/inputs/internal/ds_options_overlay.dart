import 'package:design_system/src/common/inputs/internal/ds_options_panel.dart';
import 'package:design_system/src/common/overlays/ds_overlay_action.dart';
import 'package:design_system/src/common/overlays/internal/ds_overlay_route.dart';
import 'package:design_system/src/mobile/overlays/ds_bottom_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the list of a picker row or a MultiSelect in a bottom sheet titled
/// with the field's label (`Mobile/BottomSheet` with the Sheet menu). It
/// scrolls a long list within the window. Focus moves into the list and
/// returns to the opener when it closes. The source keeps the open list in
/// step with the field (see [DsOptionsPanel]).
abstract final class DsOptionsOverlay {
  /// Completes with the chosen value, or null when the list is dismissed.
  static Future<T?> chooseOne<T extends Object>(
    BuildContext anchor, {
    required String title,
    required ValueListenable<DsOptionsSnapshot<T>> source,
    ValueChanged<String>? onQueryChanged,
    String? searchPlaceholder,
    String? emptyText,
    bool useRootNavigator = false,
  }) {
    return DsBottomSheet.show<T>(
      anchor,
      useRootNavigator: useRootNavigator,
      builder: (_) => DsBottomSheet<T>(
        title: title,
        child: Builder(
          builder: (overlay) => DsOptionsPanel<T>(
            source: source,
            multiple: false,
            sheet: true,
            onQueryChanged: onQueryChanged,
            searchPlaceholder: searchPlaceholder,
            emptyText: emptyText,
            onChosen: (value) => DsOverlayRoute.close<T>(overlay, value),
          ),
        ),
      ),
    );
  }

  /// Reports every change through [onChanged]; completes when the list is
  /// closed (the sheet's [doneLabel] button, Escape, a tap outside).
  static Future<void> chooseMany<T extends Object>(
    BuildContext anchor, {
    required String title,
    required ValueListenable<DsOptionsSnapshot<T>> source,
    required ValueChanged<List<T>> onChanged,
    required String doneLabel,
    String? searchPlaceholder,
    String? emptyText,
    bool useRootNavigator = false,
  }) async {
    await DsBottomSheet.show<void>(
      anchor,
      useRootNavigator: useRootNavigator,
      builder: (_) => DsBottomSheet<void>(
        title: title,
        primaryAction: DsOverlayAction<void>(label: doneLabel),
        child: DsOptionsPanel<T>(
          source: source,
          multiple: true,
          sheet: true,
          searchPlaceholder: searchPlaceholder,
          emptyText: emptyText,
          onToggled: onChanged,
        ),
      ),
    );
  }
}
