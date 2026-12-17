import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// Colors of `Shared/Button/*` and `Shared/IconButton` per type, tone and
/// availability, from the variable bindings of the Figma variants.
abstract final class DsActionStyles {
  static DsActionStyle of(
    ColorScheme scheme, {
    required DsButtonType type,
    required DsActionTone tone,
    required bool enabled,
  }) {
    final destructive = tone == DsActionTone.destructive;
    final accent = destructive ? scheme.error : scheme.primary;
    final outline = type == DsButtonType.outlined;

    if (!enabled) {
      return DsActionStyle.disabled(
        scheme,
        filled: type == DsButtonType.primary || type == DsButtonType.secondary,
        focusRing: type == DsButtonType.primary
            ? (destructive ? scheme.onError : scheme.onPrimary)
            : accent,
        border: outline
            ? BorderSide(
                color: scheme.outlineVariant,
                // The token decides the width, not Flutter's default.
                // ignore: avoid_redundant_argument_values
                width: DsSize.strokeDefault,
              )
            : null,
      );
    }

    return switch (type) {
      DsButtonType.primary => DsActionStyle(
        background: accent,
        content: destructive ? scheme.onError : scheme.onPrimary,
        stateLayer: destructive ? scheme.onError : scheme.onPrimary,
        focusRing: destructive ? scheme.onError : scheme.onPrimary,
      ),
      DsButtonType.secondary => DsActionStyle(
        background: destructive
            ? scheme.errorContainer
            : scheme.secondaryContainer,
        content: destructive
            ? scheme.onErrorContainer
            : scheme.onSecondaryContainer,
        stateLayer: destructive
            ? scheme.onErrorContainer
            : scheme.onSecondaryContainer,
        focusRing: accent,
      ),
      DsButtonType.outlined => DsActionStyle(
        border: BorderSide(
          color: scheme.outline,
          // The token decides the width, not Flutter's default.
          // ignore: avoid_redundant_argument_values
          width: DsSize.strokeDefault,
        ),
        content: accent,
        stateLayer: accent,
        focusRing: accent,
      ),
      DsButtonType.text => DsActionStyle(
        content: accent,
        stateLayer: accent,
        focusRing: accent,
      ),
    };
  }
}
