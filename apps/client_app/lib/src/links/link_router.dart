import 'package:brand/brand.dart';
import 'package:shared/shared.dart';

/// Turns the path of a link of the app into the route it opens, or null when
/// the pattern does not match. [segments] come without the language prefix.
typedef LinkResolver = String? Function(List<String> segments);

/// One pattern of the link router (Story 103.8), for example the private
/// link `/i/{token}` of Story 106.3.
class LinkPattern {
  const LinkPattern({required this.name, required this.resolve});

  /// `/{prefix}/{id}`: a path of two segments whose first is [prefix] and
  /// whose second is a plain id.
  factory LinkPattern.withId({
    required String name,
    required String prefix,
    required String Function(String id) path,
  }) => LinkPattern(
    name: name,
    resolve: (segments) {
      if (segments.length != 2 || segments.first != prefix) return null;
      final id = segments[1];
      return LinkRouter.isPlainId(id) ? path(id) : null;
    },
  );

  final String name;
  final LinkResolver resolve;
}

/// Resolves the links of the app to routes (BRQ-01 S8 step 2, FR-009).
///
/// Only `https` links of [hosts] match; an optional language prefix is
/// ignored; the first matching pattern wins. Anything else resolves to null.
class LinkRouter {
  LinkRouter({required Set<String> hosts, required List<LinkPattern> patterns})
    : hosts = Set.unmodifiable(hosts.map((host) => host.toLowerCase())),
      _patterns = List.of(patterns);

  /// The links the client app opens (Story 103.8): `/e/{event_id}` and
  /// `/u/{user_id}` (Q-INVITATIONS-2; the profile path is Story 103.8 D1),
  /// and `/i/{token}`, the private link of Story 106.3. The hosts are the
  /// brand's deep-link hosts.
  factory LinkRouter.brand() => LinkRouter(
    hosts: BrandConfig.deepLinkHosts,
    patterns: [
      // The event page (Story 103.2): guests and users alike, no sign-in.
      LinkPattern.withId(
        name: 'event',
        prefix: 'e',
        path: ClientEventsPaths.eventPageOf,
      ),
      // A private link (Story 106.3): guests and users alike.
      LinkPattern.withId(
        name: 'private_invite',
        prefix: 'i',
        path: ClientEventsPaths.privateInviteOf,
      ),
      LinkPattern.withId(
        name: 'profile',
        prefix: 'u',
        path: ClientProfilePaths.publicProfileOf,
      ),
    ],
  );

  /// The hosts the router accepts, lower-case: the ones the app is verified
  /// for (iOS associated domains, Android app links).
  final Set<String> hosts;

  static const _languages = {'kk', 'ru', 'en'};
  static final _plainId = RegExp(r'^[A-Za-z0-9_-]+$');

  final List<LinkPattern> _patterns;

  static bool isPlainId(String value) => _plainId.hasMatch(value);

  String? resolve(Uri uri) {
    if (uri.scheme != 'https' || !hosts.contains(uri.host.toLowerCase())) {
      return null;
    }
    var segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isNotEmpty && _languages.contains(segments.first)) {
      segments = segments.sublist(1);
    }
    if (segments.isEmpty) return null;
    for (final pattern in _patterns) {
      final path = pattern.resolve(segments);
      if (path != null) return path;
    }
    return null;
  }
}
