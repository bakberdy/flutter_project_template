import 'package:client_test_support/src/shared/fake_catalog_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:get_it/get_it.dart';

/// How the server answers `GET /v1/users/{id}` for a person.
enum FakePublicProfileState {
  /// The profile is shown.
  visible,

  /// The owner blocked the viewer: `404 PROFILE_NOT_AVAILABLE` (BRQ-02 A1).
  blockedViewer,

  /// No such profile: the same `404 PROFILE_NOT_AVAILABLE`.
  notFound,

  /// Deleted or pending deletion: `410 USER_DELETED`, no data (BRQ-02 A2).
  deleted,
}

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

/// The organizer reputation of a person (BRQ-02 S2).
class FakeReputation {
  const FakeReputation({
    this.eventsHeld = 12,
    this.attendanceRatePercent = 80,
    this.cancellations90d = 1,
    this.forceMajeureCancellations90d = 0,
  });

  /// The rate is shown from 3 recorded events, so it is null below that.
  final int eventsHeld;
  final int? attendanceRatePercent;
  final int cancellations90d;
  final int forceMajeureCancellations90d;

  Map<String, Object?> toJson() => {
    'events_held': eventsHeld,
    'attendance_rate_percent': attendanceRatePercent,
    'cancellations_90d': cancellations90d,
    'force_majeure_cancellations_90d': forceMajeureCancellations90d,
  };
}

/// The reliability restriction of the viewer (BRQ-02 S3).
class FakeRestriction {
  const FakeRestriction({
    required this.since,
    this.reason = 'Reliability is below 50 % after 5 confirmations.',
    this.decisionId = 'decision-1',
    this.appealStatus,
  });

  final DateTime since;
  final String reason;
  final String decisionId;

  /// `under_review`, `upheld`, `rejected`; null while no appeal was made.
  final String? appealStatus;

  Map<String, Object?> toJson() => {
    'since': since.toUtc().toIso8601String(),
    'reason': reason,
    'decision_id': decisionId,
    'appeal_status': appealStatus,
  };
}

/// One person as the server keeps them.
class FakeProfileRecord {
  FakeProfileRecord({
    required this.userId,
    this.displayName = 'Aigerim',
    this.interestIds = const ['cat-sport', 'cat-music'],
    this.languages = const ['ru', 'en'],
    this.cityId = 'city-almaty',
    this.monthsOnPlatform = 5,
    this.eventsCreated = 3,
    this.eventsAttended = 7,
    this.reputation,
    this.avatar,
    this.cover,
    this.isCommercial = false,
    this.commercialSetBy,
    this.reliabilityPercent,
    this.confirmationsCounted = 0,
    this.restriction,
    this.state = FakePublicProfileState.visible,
  });

  final String userId;
  String displayName;
  List<String> interestIds;
  List<String> languages;
  String cityId;
  int monthsOnPlatform;
  int eventsCreated;
  int eventsAttended;
  FakeReputation? reputation;
  FakeMedia? avatar;
  FakeMedia? cover;
  bool isCommercial;

  /// `user` or `moderator`; null while the badge was never set.
  String? commercialSetBy;
  int? reliabilityPercent;
  int confirmationsCounted;
  FakeRestriction? restriction;

  /// How the public profile answers (other people only).
  FakePublicProfileState state;
}

/// The profile data the server keeps, shared by the fakes of own_profile,
/// public_profile, profile_editor, profile_photos and commercial: an edit,
/// a photo or the Commercial switch changes what the own profile loads next,
/// as on the real server.
///
/// [own] is the signed-in viewer's record (its id follows the viewer); a
/// test seeds it with [seedOwn] and other people with [seedPublic].
class FakeProfileServer {
  FakeProfileServer(this._sl, this._session);

  final GetIt _sl;
  final ClientViewerSession _session;

  /// The language the server names catalog items in (the `Accept-Language`
  /// of the real app); a test in ru sets `'ru'`.
  String languageCode = 'en';

  FakeProfileRecord? _own;
  final Map<String, FakeProfileRecord> _publics = {};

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
    List<String> interestIds = const ['cat-sport', 'cat-music'],
    List<String> languages = const ['ru', 'en'],
    String cityId = 'city-almaty',
    int monthsOnPlatform = 5,
    int eventsCreated = 3,
    int eventsAttended = 7,
    FakeReputation? reputation,
    FakeMedia? avatar,
    FakeMedia? cover,
    bool isCommercial = false,
    String? commercialSetBy,
    int? reliabilityPercent,
    int confirmationsCounted = 0,
    FakeRestriction? restriction,
  }) {
    final record = FakeProfileRecord(
      userId: _session.viewer.userId ?? 'user-1',
      displayName: displayName,
      interestIds: interestIds,
      languages: languages,
      cityId: cityId,
      monthsOnPlatform: monthsOnPlatform,
      eventsCreated: eventsCreated,
      eventsAttended: eventsAttended,
      reputation: reputation,
      avatar: avatar,
      cover: cover,
      isCommercial: isCommercial,
      commercialSetBy: commercialSetBy,
      reliabilityPercent: reliabilityPercent,
      confirmationsCounted: confirmationsCounted,
      restriction: restriction,
    );
    for (final photo in [avatar, cover].nonNulls) {
      media[photo.id] = photo;
    }
    return _own = record;
  }

  /// Adds another person's profile, shown as [state] says.
  FakeProfileRecord seedPublic(
    String userId, {
    String displayName = 'Dana',
    List<String> interestIds = const ['cat-art', 'cat-food'],
    List<String> languages = const ['kk', 'ru'],
    String cityId = 'city-astana',
    int monthsOnPlatform = 8,
    int eventsCreated = 4,
    int eventsAttended = 9,
    FakeReputation? reputation,
    FakeMedia? avatar,
    FakeMedia? cover,
    bool isCommercial = false,
    FakePublicProfileState state = FakePublicProfileState.visible,
  }) => _publics[userId] = FakeProfileRecord(
    userId: userId,
    displayName: displayName,
    interestIds: interestIds,
    languages: languages,
    cityId: cityId,
    monthsOnPlatform: monthsOnPlatform,
    eventsCreated: eventsCreated,
    eventsAttended: eventsAttended,
    reputation: reputation,
    avatar: avatar,
    cover: cover,
    isCommercial: isCommercial,
    state: state,
  );

  /// The record behind `GET /v1/users/{userId}`; null when there is none.
  FakeProfileRecord? publicRecord(String userId) => _publics[userId];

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

  String _catalogName(
    List<({String id, FakeCatalogNames names})> items,
    String id,
  ) {
    for (final item in items) {
      if (item.id == id) {
        return switch (languageCode) {
          'ru' => item.names.ru,
          'kk' => item.names.kk,
          _ => item.names.en,
        };
      }
    }
    return id;
  }

  Map<String, Object?> _city(String id) {
    final catalog = _sl<FakeCatalogRemoteDataSource>();
    return {
      'id': id,
      'name': _catalogName(
        [for (final c in catalog.seededCities) (id: c.id, names: c.names)],
        id,
      ),
    };
  }

  List<Map<String, Object?>> _interests(List<String> ids) {
    final catalog = _sl<FakeCatalogRemoteDataSource>();
    final items = [
      for (final c in catalog.seededCategories) (id: c.id, names: c.names),
    ];
    return [
      for (final id in ids) {'id': id, 'name': _catalogName(items, id)},
    ];
  }

  Map<String, Object?> _stats(FakeProfileRecord record) => {
    'events_created': record.eventsCreated,
    'events_attended': record.eventsAttended,
    'reputation': record.reputation?.toJson(),
  };

  /// The body of `UserOwnProfileResponse` for the own record.
  Map<String, Object?> ownJson() {
    final record = own;
    return {
      'display_name': record.displayName,
      'avatar': record.avatar?.toJson(),
      'cover': record.cover?.toJson(),
      'interests': _interests(record.interestIds),
      'spoken_languages': record.languages,
      'city': _city(record.cityId),
      'months_on_platform': record.monthsOnPlatform,
      'commercial': {
        'is_commercial': record.isCommercial,
        'set_by': record.commercialSetBy,
      },
      'stats': _stats(record),
      'reliability': {
        'percent': record.reliabilityPercent,
        'confirmations_counted': record.confirmationsCounted,
        'restriction': record.restriction?.toJson(),
      },
    };
  }

  /// The body of `UserPublicProfileResponse`. By contract it has no
  /// reliability, gender, phone, date of birth, age or exact location.
  Map<String, Object?> publicJson(FakeProfileRecord record) => {
    'user_id': record.userId,
    'display_name': record.displayName,
    'avatar': record.avatar?.toJson(),
    'cover': record.cover?.toJson(),
    'interests': _interests(record.interestIds),
    'spoken_languages': record.languages,
    'city': _city(record.cityId),
    'months_on_platform': record.monthsOnPlatform,
    'is_commercial': record.isCommercial,
    'stats': _stats(record),
  };

  /// Whether [id] is a city of the catalog.
  bool isCity(String id) =>
      _sl<FakeCatalogRemoteDataSource>().seededCities.any((c) => c.id == id);

  /// Whether [id] is a category of the catalog.
  bool isCategory(String id) => _sl<FakeCatalogRemoteDataSource>()
      .seededCategories
      .any((c) => c.id == id);
}
