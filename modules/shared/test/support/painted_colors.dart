import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// Waits until the one [SvgPicture] on screen is decoded and painted.
Future<void> settleSvg(WidgetTester tester) async {
  final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
  await tester.runAsync(
    () => (picture.bytesLoader as SvgAssetLoader).loadBytes(null),
  );
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
}

/// The distinct opaque RGB colours painted inside the boundary [key].
Future<Set<int>> paintedColors(WidgetTester tester, GlobalKey key) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data;
  });
  if (bytes == null) fail('the art was not rasterized');
  return {
    for (var i = 0; i < bytes.lengthInBytes; i += 4)
      if (bytes.getUint8(i + 3) == 0xFF) bytes.getUint32(i) >> 8,
  };
}
