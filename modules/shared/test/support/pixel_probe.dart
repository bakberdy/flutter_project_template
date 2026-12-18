import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'product_harness.dart';

/// The rendered pixels of the stage of [pumpProduct] (device pixel ratio
/// 1), to read colours at global positions.
final class PixelProbe {
  PixelProbe._(this._origin, this._width, this._bytes);

  final Offset _origin;
  final int _width;
  final ByteData _bytes;

  /// Renders the stage once.
  static Future<PixelProbe> capture(WidgetTester tester) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(productStage),
    );
    final origin = boundary.localToGlobal(Offset.zero);
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      final width = image.width;
      image.dispose();
      return (data, width);
    });
    final (data, width) = bytes ?? (null, 0);
    if (data == null) throw StateError('The stage did not render');
    return PixelProbe._(origin, width, data);
  }

  /// The colour at the global [position].
  ui.Color at(Offset position) {
    final local = position - _origin;
    final index = (local.dy.floor() * _width + local.dx.floor()) * 4;
    return ui.Color.fromARGB(
      _bytes.getUint8(index + 3),
      _bytes.getUint8(index),
      _bytes.getUint8(index + 1),
      _bytes.getUint8(index + 2),
    );
  }
}

/// Whether a colour is [expected] within a channel delta of 8 (anti-aliasing).
Matcher closeToColor(ui.Color expected) => predicate<ui.Color>(
  (actual) =>
      ((actual.r - expected.r) * 255).abs() <= 8 &&
      ((actual.g - expected.g) * 255).abs() <= 8 &&
      ((actual.b - expected.b) * 255).abs() <= 8,
  'close to $expected',
);
