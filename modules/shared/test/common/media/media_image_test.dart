import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:core/core.dart';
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

  test('a media URL gives a provider of the resolved URL', () async {
    final image = resolveMediaImage('/media/a.png', baseUrl: base);
    expect(
      await image?.obtainKey(ImageConfiguration.empty),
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

  test('an address that is refused gives no provider', () {
    expect(resolveMediaImage('http://cdn.example.test/a.png'), isNull);
    expect(
      resolveMediaImage('http://localhost/a.png'),
      Env.isDevelopment ? isNotNull : isNull,
    );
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
      await _load(resolveMediaImage(url, isDevelopment: true));
      await _load(resolveMediaImage(url, isDevelopment: true));

      expect(requested, ['/media/a.png'], reason: 'the second is not loaded');
      expect(device.listSync(recursive: true), isEmpty);
    });

    test('is asked for without its version', () async {
      await _load(resolveMediaImage(url, version: 1, isDevelopment: true));
      await _load(resolveMediaImage(url, version: 2, isDevelopment: true));

      expect(requested, ['/media/a.png', '/media/a.png']);
    });

    test('is decoded to fit the box, at its own aspect ratio', () async {
      final box = resolveMediaImage(
        url,
        maxWidth: 10,
        maxHeight: 10,
        isDevelopment: true,
      );
      expect(await _load(box), (10, 5));

      final wide = resolveMediaImage(url, maxWidth: 20, isDevelopment: true);
      expect(await _load(wide), (20, 10));

      final larger = resolveMediaImage(url, maxWidth: 400, isDevelopment: true);
      expect(await _load(larger), (40, 20), reason: 'it is never enlarged');
    });
  });

  group('the connection of a picture', () {
    const url = 'https://media.example.test/a.png';

    /// Where the server of [url] redirects to.
    late String target;

    /// The origin of every connection.
    late List<String> connected;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);
      final picture = await _png(40, 20);
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0)
        ..listen((request) async {
          if (request.headers.host == 'media.example.test') {
            await request.response.redirect(Uri.parse(target));
          } else {
            request.response.add(picture);
            await request.response.close();
          }
        });
      addTearDown(() => server.close(force: true));

      // This one server answers for every host, without a certificate.
      connected = [];
      final client = HttpClient()
        ..findProxy = null
        ..connectionFactory = (address, _, _) {
          connected.add(address.origin);
          return Socket.startConnect(server.address, server.port);
        };
      addTearDown(() => client.close(force: true));
      debugNetworkImageHttpClientProvider = () => client;
      addTearDown(() => debugNetworkImageHttpClientProvider = null);
      addTearDown(imageCache.clear);
    });

    test('follows a redirect to another https address', () async {
      target = 'https://cdn.example.test/a.png';

      expect(await _load(resolveMediaImage(url, maxWidth: 20)), (20, 10));
      expect(connected, [
        'https://media.example.test',
        'https://cdn.example.test',
      ]);
    });

    test('does not follow a redirect to plain http', () async {
      target = 'http://cdn.example.test/a.png';

      await expectLater(
        _load(resolveMediaImage(url, maxWidth: 20)),
        throwsUnsupportedError,
      );
      expect(connected, ['https://media.example.test']);
    });

    test('is plain http to a local server in development', () async {
      const local = 'http://192.168.1.20:8082/a.png';

      expect(
        await _load(resolveMediaImage(local, isDevelopment: true)),
        (40, 20),
      );
      expect(connected, ['http://192.168.1.20:8082']);
    });
  });
}
