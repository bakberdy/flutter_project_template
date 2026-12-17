import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:qr/qr.dart';

/// Encodes [data] with error correction M (decision Q2); null when [data]
/// is empty or too long for a QR code. Never asserts, so release builds
/// take the same path as tests.
QrImage? encodeQr(String data) {
  if (data.isEmpty) return null;
  try {
    return QrImage(
      QrCode(
        payload: QrPayload.fromString(data),
        // Explicit: error correction M is decision Q2.
        // ignore: avoid_redundant_argument_values
        errorCorrectLevel: QrErrorCorrectLevel.medium,
      ),
    );
  } on InputTooLongException {
    return null;
  }
}

/// Where the modules of a QR code go on a square plate: the module edge
/// `module` and the top-left `origin` of the code.
typedef QrLayout = ({double module, Offset origin});

/// Paints the dark modules of [image] (encoded from [data]) in [color],
/// centred on the plate it is given.
///
/// The module edge is snapped down to whole device pixels
/// ([devicePixelRatio]) and leaves a quiet zone of at least 4 modules and
/// at least [DsSize.qrPlatePadding] around the code where the plate
/// fits it. Modules are drawn without anti-aliasing, so neighbours leave
/// no seams.
class QrPainter extends CustomPainter {
  const QrPainter({
    required this.data,
    required this.image,
    required this.color,
    required this.devicePixelRatio,
  });

  /// The encoded text; repaints compare it instead of [image].
  final String data;
  final QrImage image;
  final Color color;
  final double devicePixelRatio;

  /// Quiet zone of the QR standard, in modules.
  static const int quietModules = 4;

  /// The module edge and code origin for a plate of [size].
  static QrLayout layout(
    Size size,
    int moduleCount,
    double devicePixelRatio,
  ) {
    final side = size.shortestSide;
    final fit = math.min(
      (side - 2 * DsSize.qrPlatePadding) / moduleCount,
      side / (moduleCount + 2 * quietModules),
    );
    final snapped = (fit * devicePixelRatio).floorToDouble() / devicePixelRatio;
    // Below one device pixel per module the code cannot be snapped.
    final module = snapped > 0
        ? snapped
        : side / (moduleCount + 2 * quietModules);
    final code = module * moduleCount;
    final origin = Offset(
      ((size.width - code) / 2 * devicePixelRatio).roundToDouble() /
          devicePixelRatio,
      ((size.height - code) / 2 * devicePixelRatio).roundToDouble() /
          devicePixelRatio,
    );
    return (module: module, origin: origin);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final count = image.moduleCount;
    final (:module, :origin) = layout(size, count, devicePixelRatio);
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    final path = Path();
    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        if (!image.isDark(row, col)) continue;
        path.addRect(
          Rect.fromLTWH(
            origin.dx + col * module,
            origin.dy + row * module,
            module,
            module,
          ),
        );
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(QrPainter oldDelegate) =>
      oldDelegate.data != data ||
      oldDelegate.color != color ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
