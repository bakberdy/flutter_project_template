import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  String tokenWith(String payload) =>
      'header.${base64Url.encode(utf8.encode(payload))}.signature';

  test('reads the account, the session and the request of a token', () {
    final claims = TokenClaimsModel.tryParse(
      tokenWith(
        '{"sub": "user-1", "sid": "session-1", "nonce": "nonce-1"}',
      ),
    );

    expect(
      claims,
      const TokenClaimsModel(
        sub: 'user-1',
        sid: 'session-1',
        nonce: 'nonce-1',
      ),
    );
  });

  test('a claim that is missing stays unknown', () {
    final claims = TokenClaimsModel.tryParse(tokenWith('{"sub": "user-1"}'));

    expect(claims, const TokenClaimsModel(sub: 'user-1'));
  });

  for (final (reason, token) in [
    ('it is opaque', 'opaque-token'),
    ('a part is missing', 'header.payload'),
    ('the payload is not Base64', 'header.§§.signature'),
    ('the payload is not JSON', tokenWith('user-1')),
    ('the payload is no object', tokenWith('["user-1"]')),
    ('a claim has another type', tokenWith('{"sub": 1}')),
  ]) {
    test('a token cannot be read when $reason', () {
      expect(TokenClaimsModel.tryParse(token), isNull);
    });
  }

  test('writes what it reads', () {
    const claims = TokenClaimsModel(sub: 'user-1', sid: 's', nonce: 'n');

    expect(TokenClaimsModel.fromJson(claims.toJson()), claims);
  });
}
