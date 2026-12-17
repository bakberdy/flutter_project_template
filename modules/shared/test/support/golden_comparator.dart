import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// A [LocalFileComparator] that forgives anti-aliasing noise between Linux
/// runs and nothing else: a pixel counts as different when
/// one of its RGBA channels differs by more than [channelTolerance], and
/// the golden passes only when at most [maxPixels] pixels — and at most
/// [maxShare] of all pixels — differ. A missing divider or icon fails. A
/// size change always fails.
class GoldenComparator extends LocalFileComparator {
  GoldenComparator(super.testFile);

  /// Largest channel difference (0–255) that is not a difference.
  static const int channelTolerance = 8;

  /// Most pixels that may differ.
  static const int maxPixels = 50;

  /// Largest share of the pixels (0–1) that may differ.
  static const double maxShare = 0.0005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final goldenBytes = await getGoldenBytes(golden);
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      goldenBytes,
    );
    final excess = result.passed
        ? 0
        : await differingPixels(imageBytes, Uint8List.fromList(goldenBytes));
    if (excess != null && excess <= 0) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }

  /// How many pixels of [test] differ from [master] beyond the budget:
  /// zero or less passes; null when the sizes differ.
  static Future<int?> differingPixels(Uint8List test, Uint8List master) async {
    final (testWidth, testHeight, testPixels) = await _rgba(test);
    final (width, height, masterPixels) = await _rgba(master);
    if (testWidth != width || testHeight != height) return null;
    var count = 0;
    for (var i = 0; i < masterPixels.lengthInBytes; i += 4) {
      for (var channel = 0; channel < 4; channel++) {
        final delta =
            (testPixels.getUint8(i + channel) -
                    masterPixels.getUint8(i + channel))
                .abs();
        if (delta > channelTolerance) {
          count++;
          break;
        }
      }
    }
    final budget = math.min(maxPixels, (width * height * maxShare).floor());
    return count - budget;
  }

  static Future<(int, int, ByteData)> _rgba(Uint8List png) async {
    final codec = await ui.instantiateImageCodec(png);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final data = await image.toByteData();
    final size = (image.width, image.height);
    image.dispose();
    codec.dispose();
    if (data == null) throw StateError('The image could not be read');
    return (size.$1, size.$2, data);
  }
}
