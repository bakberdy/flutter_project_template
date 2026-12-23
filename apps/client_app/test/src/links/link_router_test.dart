import 'dart:convert';
import 'dart:io';

import 'package:client_app/src/links/link_router.dart';
import 'package:flutter_test/flutter_test.dart';

const _hosts = {'example.test', 'www.example.test'};

String _itemPath(String id) => '/item/$id';

String _userPath(String id) => '/user/$id';

LinkRouter _router() => LinkRouter(
  hosts: _hosts,
  patterns: [
    LinkPattern.withId(name: 'item', prefix: 'e', path: _itemPath),
    LinkPattern.withId(name: 'user', prefix: 'u', path: _userPath),
  ],
);

/// The production brand file, found from the working directory upwards.
Map<String, Object?> _productionBrand() {
  var directory = Directory.current.absolute;
  while (true) {
    final file = File('${directory.path}/config/brand/brand.production.json');
    if (file.existsSync()) {
      return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      fail('config/brand/brand.production.json not found');
    }
    directory = parent;
  }
}

void main() {
  group('LinkRouter', () {
    test('opens a link of a pattern', () {
      expect(
        _router().resolve(Uri.parse('https://example.test/e/abc-1')),
        _itemPath('abc-1'),
      );
    });

    test('accepts www, a language prefix, a slash, query and fragment', () {
      final router = _router();
      for (final url in [
        'https://www.example.test/e/x1',
        'https://example.test/ru/e/x1',
        'https://example.test/kk/e/x1/',
        'https://example.test/en/e/x1?utm=a#b',
      ]) {
        expect(
          router.resolve(Uri.parse(url)),
          _itemPath('x1'),
          reason: url,
        );
      }
    });

    test('opens a link of another pattern', () {
      expect(
        _router().resolve(Uri.parse('https://example.test/u/u1')),
        _userPath('u1'),
      );
    });

    test('ignores links it does not know', () {
      final router = _router();
      for (final url in [
        'https://example.test/e/',
        'https://example.test/e/a/b',
        'https://example.test/e/a%20b',
        'https://example.test/ru/about',
        'https://example.test/',
        'http://example.test/e/a',
        'https://other.kz/e/a',
        'custom-scheme://e/a',
        '/home/profile',
      ]) {
        expect(router.resolve(Uri.parse(url)), isNull, reason: url);
      }
    });

    test('the first matching pattern wins', () {
      final router = LinkRouter(
        hosts: _hosts,
        patterns: [
          LinkPattern.withId(
            name: 'a',
            prefix: 'e',
            path: _itemPath,
          ),
          LinkPattern.withId(
            name: 'b',
            prefix: 'e',
            path: _userPath,
          ),
        ],
      );
      expect(
        router.resolve(Uri.parse('https://example.test/e/tok')),
        _itemPath('tok'),
      );
    });
  });

  group('LinkRouter.brand', () {
    test('accepts the deep-link hosts of the production brand file', () {
      final production = _productionBrand();

      expect(
        LinkRouter.brand().hosts,
        '${production['BRAND_DEEP_LINK_HOSTS']}'
            .split(',')
            .map((host) => host.trim())
            .toSet(),
      );
    });

    test('has no patterns: no link of a brand host opens anything', () {
      final router = LinkRouter.brand();
      final host = router.hosts.first;

      for (final path in ['/e/abc-1', '/ru/e/abc-1', '/u/user-1', '/x/abc']) {
        expect(
          router.resolve(Uri.parse('https://$host$path')),
          isNull,
          reason: path,
        );
      }
    });
  });
}
