import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_comparator.dart';

/// A 200 × 100 white PNG with [dark] pixels painted black (x, y) and every
/// other pixel shifted by [tint] in red.
Future<Uint8List> _png({List<(int, int)> dark = const [], int tint = 0}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawRect(
      const ui.Rect.fromLTWH(0, 0, 200, 100),
      ui.Paint()..color = ui.Color.fromARGB(255, 255 - tint, 255, 255),
    );
  for (final (x, y) in dark) {
    canvas.drawRect(
      ui.Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1),
      ui.Paint()..color = const ui.Color(0xFF000000),
    );
  }
  final image = await recorder.endRecording().toImage(200, 100);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (bytes == null) throw StateError('No PNG');
  return bytes.buffer.asUint8List();
}

void main() {
  late Directory dir;
  late GoldenComparator comparator;
  final golden = Uri.parse('master.png');

  setUp(() {
    dir = Directory.systemTemp.createTempSync('golden');
    comparator = GoldenComparator(
      Uri.file('${dir.path}/comparator_test.dart'),
    );
  });
  tearDown(() => dir.deleteSync(recursive: true));

  testWidgets('a missing divider (a 1 px line) fails', (tester) async {
    await tester.runAsync(() async {
      final line = [for (var x = 0; x < 200; x++) (x, 50)];
      File('${dir.path}/master.png').writeAsBytesSync(await _png(dark: line));
      await expectLater(
        comparator.compare(await _png(), golden),
        throwsA(isA<FlutterError>()),
      );
    });
  });

  testWidgets('a few anti-aliased pixels and faint tints pass', (tester) async {
    await tester.runAsync(() async {
      File('${dir.path}/master.png').writeAsBytesSync(await _png());
      // 200 × 100 × 0.05 % = 10 pixels may differ.
      final few = [for (var x = 0; x < 10; x++) (x, 0)];
      expect(await comparator.compare(await _png(dark: few), golden), isTrue);
      expect(await comparator.compare(await _png(tint: 6), golden), isTrue);
      final more = [for (var x = 0; x < 11; x++) (x, 0)];
      await expectLater(
        comparator.compare(await _png(dark: more), golden),
        throwsA(isA<FlutterError>()),
      );
    });
  });
}
