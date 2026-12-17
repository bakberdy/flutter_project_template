import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
// The barrel does not compile until later stories; import the file itself.
import 'package:shared/src/common/media/media_image.dart';

void main() {
  const base = 'https://api.example.test/v1/';

  test('a media URL gives a disk-cached provider of the resolved URL', () {
    final image = resolveMediaImage('/media/a.png', baseUrl: base);
    expect(
      image,
      isA<CachedNetworkImageProvider>().having(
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
    expect(
      old,
      isA<CachedNetworkImageProvider>().having(
        (provider) => provider.cacheKey,
        'cacheKey',
        'https://api.example.test/media/a.png#1',
      ),
    );
    expect(updated, isNot(old));
    expect(resolveMediaImage('/media/a.png', baseUrl: base, version: 1), old);
  });

  test('the decode size hint reaches the provider', () {
    expect(
      resolveMediaImage(
        '/media/a.png',
        baseUrl: base,
        maxWidth: 240,
        maxHeight: 240,
      ),
      isA<CachedNetworkImageProvider>()
          .having((provider) => provider.maxWidth, 'maxWidth', 240)
          .having((provider) => provider.maxHeight, 'maxHeight', 240),
    );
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
}
