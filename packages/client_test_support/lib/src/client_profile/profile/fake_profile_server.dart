import 'package:client_test_support/src/testing/client_viewer.dart';

/// A photo the server keeps (a media object attached to a profile).
class FakeMedia {
  FakeMedia({required this.id, required this.url, this.alt});

  final String id;
  final String url;
  String? alt;

  Map<String, Object?> toJson() => {
    'media_id': id,
    'url': url,
    'alt_text': alt,
    'width': 1200,
    'height': 800,
  };
}

/// The own profile as the server keeps it.
class FakeProfileRecord {
  FakeProfileRecord({
    required this.userId,
    this.displayName = 'Aigerim',
    this.avatar,
  });

  final String userId;
  String displayName;
  FakeMedia? avatar;
}

/// The profile data the server keeps, shared by the fakes of own_profile,
/// profile_editor and profile_photos: an edit or a photo changes what the
/// own profile loads next, as on the real server.
///
/// [own] is the signed-in viewer's record (its id follows the viewer); a
/// test seeds it with [seedOwn].
class FakeProfileServer {
  FakeProfileServer(this._session);

  final ClientViewerSession _session;

  FakeProfileRecord? _own;

  /// Media objects by id, so "Undo" can put a removed photo back.
  final Map<String, FakeMedia> media = {};
  int _mediaCounter = 0;

  /// The own record, created with the defaults on first use.
  FakeProfileRecord get own => _own ??= FakeProfileRecord(
    userId: _session.viewer.userId ?? 'user-1',
  );

  /// Replaces the own record by one with the given values.
  FakeProfileRecord seedOwn({
    String displayName = 'Aigerim',
    FakeMedia? avatar,
  }) {
    final record = FakeProfileRecord(
      userId: _session.viewer.userId ?? 'user-1',
      displayName: displayName,
      avatar: avatar,
    );
    if (avatar != null) media[avatar.id] = avatar;
    return _own = record;
  }

  /// A new media object for [url]; `null` url makes a generated one.
  FakeMedia newMedia({String? url, String? alt}) {
    final id = 'media-${++_mediaCounter}';
    final created = FakeMedia(
      id: id,
      url: url ?? '/media/$id.jpg',
      alt: alt,
    );
    return media[id] = created;
  }

  /// The body of `UserOwnProfileResponse` for the own record.
  Map<String, Object?> ownJson() {
    final record = own;
    return {
      'user_id': record.userId,
      'display_name': record.displayName,
      'avatar': record.avatar?.toJson(),
    };
  }
}
