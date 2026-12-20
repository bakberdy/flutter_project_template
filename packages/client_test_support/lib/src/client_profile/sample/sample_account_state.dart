// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/common/data/models/session_record.dart';
import 'package:client_profile/src/common/domain/linked_provider.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// The sample account every sample data source of this module reads and
/// changes, so an edit, a new picture, an ended session or a requested
/// deletion shows in the next answer of every source. Held in memory only.
///
/// The person is the signed-in [SampleIdentity] of `SampleWorld` (from
/// `core`), so the account that signs in elsewhere is the account shown here.
/// While nobody is signed in, the module runs alone on a sample person.
class SampleAccountState {
  SampleAccountState(this._world) {
    reset();
  }

  /// The id the account starts with; its value means nothing.
  static const initialUserId = 'sample-user';

  /// The one code-free sample phone number (reserved for fiction).
  static const phoneNumber = '+1 202 555 0143';

  final SampleWorld _world;

  /// Used while the world holds no signed-in person.
  late SampleIdentity _own;

  /// The person whose sessions, picture and export request are held now.
  String? _holder;

  SampleIdentity get _identity => _world.current ?? _own;

  /// What belongs to one account is dropped when another one signs in.
  void _follow() {
    if (_holder == _identity.userId) return;
    _holder = _identity.userId;
    _resetAccountData();
  }

  String get userId => _identity.userId;
  set userId(String value) {
    // Renaming the same person's id keeps what is held for them.
    _follow();
    _identity.userId = value;
    _holder = value;
  }

  String get displayName => _identity.displayName;
  set displayName(String value) => _identity.displayName = value;

  String? get contactPhone => _identity.phone;

  bool get phoneVerified => _identity.phoneVerified;
  set phoneVerified(bool value) => _identity.phoneVerified = value;

  DateTime get createdAt => _identity.createdAt;

  DateTime? get deletionDueOn => _identity.deletionDueOn;
  set deletionDueOn(DateTime? value) => _identity.deletionDueOn = value;

  UserStatus get status => switch (_identity.status) {
    SampleAccountStatus.active => UserStatus.active,
    SampleAccountStatus.suspended => UserStatus.suspended,
    SampleAccountStatus.banned => UserStatus.banned,
    SampleAccountStatus.deletionPending => UserStatus.deletionRequested,
    SampleAccountStatus.deleted => UserStatus.deleted,
  };
  set status(UserStatus value) => _identity.status = switch (value) {
    UserStatus.active => SampleAccountStatus.active,
    UserStatus.suspended => SampleAccountStatus.suspended,
    UserStatus.banned => SampleAccountStatus.banned,
    UserStatus.deletionRequested => SampleAccountStatus.deletionPending,
    UserStatus.deleted => SampleAccountStatus.deleted,
  };

  String? _avatarUrl;
  LinkedProvider? _linkedProvider;
  List<SessionRecord> _sessions = [];
  SampleExportRequest? _exportRequest;

  String? get avatarUrl {
    _follow();
    return _avatarUrl;
  }

  set avatarUrl(String? value) {
    _follow();
    _avatarUrl = value;
  }

  LinkedProvider? get linkedProvider {
    _follow();
    return _linkedProvider;
  }

  set linkedProvider(LinkedProvider? value) {
    _follow();
    _linkedProvider = value;
  }

  List<SessionRecord> get sessions {
    _follow();
    return _sessions;
  }

  set sessions(List<SessionRecord> value) {
    _follow();
    _sessions = value;
  }

  SampleExportRequest? get exportRequest {
    _follow();
    return _exportRequest;
  }

  set exportRequest(SampleExportRequest? value) {
    _follow();
    _exportRequest = value;
  }

  /// Ends the session of the signed-in person in the world.
  void signOut() => _world.current = null;

  /// Puts the account back to its start: an active account named "Alex
  /// Morgan" with a phone number, no picture, three sessions, no data export.
  /// The world's signed-in person, if any, is left as it is.
  void reset() {
    _own = SampleIdentity(
      userId: initialUserId,
      displayName: 'Alex Morgan',
      phone: phoneNumber,
      createdAt: DateTime.utc(2026, 1, 15),
    );
    _holder = _identity.userId;
    _resetAccountData();
  }

  void _resetAccountData() {
    _avatarUrl = null;
    _linkedProvider = null;
    _exportRequest = null;
    final now = clock.now();
    _sessions = [
      SessionRecord(
        id: 'session-this-device',
        platform: SessionPlatform.ios,
        deviceLabel: 'iPhone',
        appVersion: '1.0.0',
        lastActiveAt: now,
        isCurrent: true,
      ),
      SessionRecord(
        id: 'session-tablet',
        platform: SessionPlatform.android,
        deviceLabel: 'Tablet',
        appVersion: '1.0.0',
        lastActiveAt: now.subtract(const Duration(days: 1)),
        isCurrent: false,
      ),
      SessionRecord(
        id: 'session-phone',
        platform: SessionPlatform.android,
        appVersion: '0.9.0',
        lastActiveAt: now.subtract(const Duration(days: 6)),
        isCurrent: false,
      ),
    ];
  }

  ProfileRecord get profile => ProfileRecord(
    displayName: displayName,
    avatarUrl: avatarUrl,
    phoneNumber: contactPhone,
    linkedProvider: linkedProvider,
  );
}

/// The data export the sample account asked for. Its state follows from the
/// time passed since [requestedAt] (see `SampleDataExportRemoteDataSource`).
class SampleExportRequest {
  const SampleExportRequest({required this.id, required this.requestedAt});

  final String id;
  final DateTime requestedAt;
}
