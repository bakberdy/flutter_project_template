import 'package:client_profile/src/common/data/models/profile_record.dart';
import 'package:client_profile/src/common/data/models/session_record.dart';
import 'package:client_profile/src/common/domain/linked_provider.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The one sample account every sample data source of this module reads and
/// changes, so an edit, a new picture, an ended session or a requested
/// deletion shows in the next answer of every source. Held in memory only.
///
/// It is private to this module: the account a sign-in creates elsewhere does
/// not reach it.
@singleton
class SampleAccountState {
  SampleAccountState() {
    reset();
  }

  /// The id the account starts with; its value means nothing.
  static const initialUserId = 'sample-user';

  /// The one code-free sample phone number (reserved for fiction).
  static const phoneNumber = '+1 202 555 0143';

  late String userId;
  late String displayName;
  late String? avatarUrl;
  late String? contactPhone;
  late LinkedProvider? linkedProvider;
  late UserStatus status;
  late bool phoneVerified;
  late DateTime createdAt;
  late List<SessionRecord> sessions;
  late SampleExportRequest? exportRequest;
  late DateTime? deletionDueOn;

  /// The restriction a restricted account shows, if any.
  AccountRestriction? restriction;

  /// Puts the account back to its start: an active account named "Alex
  /// Morgan" with a phone number, no picture, three sessions, no data export.
  void reset() {
    userId = initialUserId;
    displayName = 'Alex Morgan';
    avatarUrl = null;
    contactPhone = phoneNumber;
    linkedProvider = null;
    status = UserStatus.active;
    phoneVerified = true;
    createdAt = DateTime.utc(2026, 1, 15);
    restriction = null;
    exportRequest = null;
    deletionDueOn = null;
    final now = DateTime.now();
    sessions = [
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
