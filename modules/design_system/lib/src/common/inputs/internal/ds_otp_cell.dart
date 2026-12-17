import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// `.Shared/Internal/OTPCell`: one digit, 64 high, `Surface Container Low`
/// with a 1 dp `Outline` stroke (`Error` with an error), Corner/Large, the
/// digit in `headline/medium`. The current cell of a focused input carries a
/// 2 dp inner `Primary` ring that never changes the layout. Disabled is at
/// the disabled opacity.
class DsOtpCell extends StatelessWidget {
  const DsOtpCell({
    required this.digit,
    required this.focused,
    required this.error,
    required this.disabled,
    super.key,
  });

  final String digit;
  final bool focused;
  final bool error;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final cell = DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: DsShape.radiusLarge,
          side: BorderSide(
            color: error ? scheme.error : scheme.outline,
            // The token decides the width, not Flutter's default.
            // ignore: avoid_redundant_argument_values
            width: DsSize.strokeDefault,
          ),
        ),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: focused
            ? ShapeDecoration(
                shape: RoundedRectangleBorder(
                  borderRadius: DsShape.radiusLarge,
                  side: context.dsElevations.focusIndicator.copyWith(
                    color: error ? scheme.error : scheme.primary,
                  ),
                ),
              )
            : const BoxDecoration(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.otpCell),
          child: Center(
            child: Text(
              digit,
              maxLines: 1,
              style: context.dsText.headlineMedium?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
    return disabled
        ? Opacity(opacity: DsState.disabledContent, child: cell)
        : cell;
  }
}
