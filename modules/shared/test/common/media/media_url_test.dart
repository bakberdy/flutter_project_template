import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

/// The address of [url] in a production build, then in a development build.
List<String?> _inEachBuild(String url, {String? baseUrl}) => [
  for (final isDevelopment in const [false, true])
    resolveMediaUrl(url, baseUrl: baseUrl, isDevelopment: isDevelopment),
];

void main() {
  const base = 'https://api.example.test/v1/';

  test('an absolute URL passes through', () {
    expect(
      resolveMediaUrl(' https://cdn.example.test/a.png ', baseUrl: base),
      'https://cdn.example.test/a.png',
    );
  });

  test('a relative URL resolves against the origin of the base URL', () {
    expect(
      resolveMediaUrl('/media/a.png', baseUrl: base),
      'https://api.example.test/media/a.png',
    );
    expect(
      resolveMediaUrl('media/a.png', baseUrl: base),
      'https://api.example.test/media/a.png',
    );
  });

  test('a blank or missing URL gives null', () {
    expect(resolveMediaUrl(null, baseUrl: base), isNull);
    expect(resolveMediaUrl('', baseUrl: base), isNull);
    expect(resolveMediaUrl('   ', baseUrl: base), isNull);
  });

  test('without a usable base URL a relative URL gives null', () {
    expect(resolveMediaUrl('media/a.png'), isNull);
    expect(resolveMediaUrl('media/a.png', baseUrl: 'not a url'), isNull);
  });

  group('accepted in every build:', () {
    for (final url in const [
      'https://cdn.example.test/a.png',
      'https://cdn.example.test:8443/media/a.png?size=80#v1',
      'https://192.168.1.20/a.png',
    ]) {
      test(url, () => expect(_inEachBuild(url), [url, url]));
    }

    test('a scheme in capitals', () {
      expect(
        _inEachBuild('HTTPS://cdn.example.test/a.png'),
        everyElement('https://cdn.example.test/a.png'),
      );
    });
  });

  group('accepted in a development build only:', () {
    for (final host in const [
      'localhost',
      '127.0.0.1',
      '[::1]',
      '10.0.2.2',
      '172.16.0.4',
      '172.31.0.4',
      '192.168.1.20',
      'my-mac.local',
    ]) {
      final url = 'http://$host:8082/media/a.png';
      test(url, () => expect(_inEachBuild(url), [null, url]));
    }

    test('a relative URL of a local server', () {
      expect(
        _inEachBuild('/media/a.png', baseUrl: 'http://localhost:8082/v1/'),
        [null, 'http://localhost:8082/media/a.png'],
      );
    });

    test('the flavor says which build it is', () {
      expect(
        resolveMediaUrl('http://localhost/a.png'),
        Env.isDevelopment ? isNotNull : isNull,
      );
    });
  });

  group('refused in every build:', () {
    for (final url in const [
      'http://cdn.example.test/a.png',
      'HTTP://cdn.example.test/a.png',
      'file:///data/avatar.jpg',
      'content://media/external/images/1',
      'data:image/png;base64,AAAA',
      'ftp://cdn.example.test/a.png',
      'javascript:alert(1)',
      // Without a host.
      'https:///a.png',
      'https:a.png',
      // Not an address.
      'https://[cdn/a.png',
      '//cdn.example.test:99999999999999999999/a.png',
      // A public host that looks like a local one.
      'http://localhost.example.test/a.png',
      'http://localhost@cdn.example.test/a.png',
      'http://mac.local.example.test/a.png',
      'http://10.0.0.1.example.test/a.png',
      'http://10.0.0.256/a.png',
      'http://210.0.0.1/a.png',
      'http://172.15.0.1/a.png',
      'http://172.32.0.1/a.png',
      'http://192.169.0.1/a.png',
    ]) {
      test(url, () => expect(_inEachBuild(url), [null, null]));
    }

    test('another host in a relative URL of a local server', () {
      expect(
        _inEachBuild(
          '//cdn.example.test/a.png',
          baseUrl: 'http://localhost:8082/v1/',
        ),
        [null, null],
      );
    });
  });
}
