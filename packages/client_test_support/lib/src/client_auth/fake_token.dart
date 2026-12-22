import 'dart:convert';

/// A token as the realm issues them (a JSON Web Token), with only the claims
/// the app reads and without a real signature.
String fakeToken({String? sub, String? sid, String? nonce}) {
  String part(Map<String, String> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return [
    part({'alg': 'RS256', 'typ': 'JWT'}),
    part({'sub': ?sub, 'sid': ?sid, 'nonce': ?nonce}),
    'signature',
  ].join('.');
}
