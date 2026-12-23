import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// The barrel does not compile until later stories; import the file itself.
import 'package:shared/src/common/media/media_image.dart';

/// A picture file of [width] x [height] pixels.
Future<List<int>> _png(int width, int height) async {
  final image = await createTestImage(width: width, height: height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) throw StateError('No PNG');
  return data.buffer.asUint8List();
}

/// The width and height of [image] once it is loaded.
Future<(int, int)> _load(ImageProvider? image) {
  if (image == null) throw ArgumentError.notNull('image');
  final size = Completer<(int, int)>();
  final stream = image.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      size.complete((info.image.width, info.image.height));
      info.dispose();
      stream.removeListener(listener);
    },
    onError: size.completeError,
  );
  stream.addListener(listener);
  return size.future;
}

void main() {
  const base = 'https://api.example.test/v1/';

  test('a media URL gives a provider of the resolved URL', () {
    final image = resolveMediaImage('/media/a.png', baseUrl: base);
    expect(
      image,
      isA<NetworkImage>().having(
        (provider) => provider.url,
        'url',
        'https://api.example.test/media/a.png',
      ),
    );
  });

  test('the same URL gives equal providers, so the cache serves it again', () {
    final first = resolveMediaImage('/media/a.png', baseUrl: base);
    final second = resolveMediaImage(
      'https://api.example.test/media/a.png',
      baseUrl: base,
    );
    expect(second, first);
    expect(second.hashCode, first.hashCode);
    expect(resolveMediaImage('/media/b.png', baseUrl: base), isNot(first));
  });

  test('an unresolvable URL gives no provider', () {
    expect(resolveMediaImage(null, baseUrl: base), isNull);
    expect(resolveMediaImage('   ', baseUrl: base), isNull);
  });

  test('a version is part of the cache key: a new upload is fetched', () {
    final old = resolveMediaImage('/media/a.png', baseUrl: base, version: 1);
    final updated = resolveMediaImage(
      '/media/a.png',
      baseUrl: base,
      version: 2,
    );
    expect(updated, isNot(old));
    expect(resolveMediaImage('/media/a.png', baseUrl: base, version: 1), old);
  });

  testWidgets('the decode size is the logical size in physical pixels', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late int size;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          size = mediaDecodeSize(context, 80);
          return const SizedBox.shrink();
        },
      ),
    );
    expect(size, 240);
  });

  group('a picture of the server', () {
    late HttpServer server;
    late Directory device;
    late List<String> requested;
    late String url;

    setUp(() async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      // The server is a real one on the loopback address.
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);
      final picture = await _png(40, 20);
      requested = [];
      server = (await HttpServer.bind(InternetAddress.loopbackIPv4, 0))
        ..listen((request) async {
          requested.add('${request.uri}');
          request.response
            ..headers.contentType = ContentType('image', 'png')
            ..add(picture);
          await request.response.close();
        });
      addTearDown(() => server.close(force: true));
      url = 'http://${server.address.address}:${server.port}/media/a.png';

      // Every folder a plugin may ask the platform for.
      device = Directory.systemTemp.createTempSync('media_image_');
      addTearDown(() => device.deleteSync(recursive: true));
      const paths = MethodChannel('plugins.flutter.io/path_provider');
      final messenger = binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(paths, (_) async => device.path);
      addTearDown(() => messenger.setMockMethodCallHandler(paths, null));
      addTearDown(imageCache.clear);
    });

    test('is kept in memory, and no file of it is written', () async {
      await _load(resolveMediaImage(url));
      await _load(resolveMediaImage(url));

      expect(requested, ['/media/a.png'], reason: 'the second is not loaded');
      expect(device.listSync(recursive: true), isEmpty);
    });

    test('is asked for without its version', () async {
      await _load(resolveMediaImage(url, version: 1));
      await _load(resolveMediaImage(url, version: 2));

      expect(requested, ['/media/a.png', '/media/a.png']);
    });

    test('is decoded to fit the box, at its own aspect ratio', () async {
      final box = resolveMediaImage(url, maxWidth: 10, maxHeight: 10);
      expect(await _load(box), (10, 5));

      final wide = resolveMediaImage(url, maxWidth: 20);
      expect(await _load(wide), (20, 10));

      final larger = resolveMediaImage(url, maxWidth: 400);
      expect(await _load(larger), (40, 20), reason: 'it is never enlarged');
    });
  });
}
