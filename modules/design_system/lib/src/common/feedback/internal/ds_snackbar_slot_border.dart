import 'package:design_system/src/common/feedback/internal/ds_snackbar_layout.dart';
import 'package:material_ui/material_ui.dart';

/// The shape of the Material `SnackBar` around the design-system snackbar: only
/// the rectangle the snackbar occupies ([DsSnackbarLayout]), so the
/// transparent rest of the full-width slot lets taps through to the
/// screen. Paints nothing.
class DsSnackbarSlotBorder extends ShapeBorder {
  const DsSnackbarSlotBorder();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(
        DsSnackbarLayout.of(
          rect.width,
        ).rectIn(rect, textDirection ?? TextDirection.ltr),
      );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) => other is DsSnackbarSlotBorder;

  @override
  int get hashCode => (DsSnackbarSlotBorder).hashCode;
}
