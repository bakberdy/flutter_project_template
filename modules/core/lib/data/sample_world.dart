import 'package:injectable/injectable.dart';

/// What an account of the sample data is in. A [deleted] account is gone: it
/// only shows up as the owner of a number, as "Deleted user".
enum SampleAccountStatus { active, suspended, banned, deletionPending, deleted }

/// The person the sample data sources agree on. Sign-in, the profile and the
/// settings each have a sample data source in their own module, and none may
/// import another: they share this object from `core` instead, so the account
/// that signs in is the account the profile shows, the consents it gave are
/// the ones the settings list, and deleting it ends the session.
class SampleIdentity {
  SampleIdentity({
    required this.userId,
    required this.displayName,
    this.phone,
    this.phoneVerified = true,
    this.status = SampleAccountStatus.active,
    this.restrictionReason,
    this.blockedUntil,
    this.deletionDueOn,
    DateTime? createdAt,
    Iterable<String> consents = const [],
  }) : createdAt = createdAt ?? DateTime.now(),
       grantedConsents = {...consents};

  String userId;
  String displayName;

  /// The verified phone number in E.164 form; null for a person who signed in
  /// with a provider and has not added one.
  String? phone;
  bool phoneVerified;
  SampleAccountStatus status;

  /// Why a suspended or banned account is restricted, and until when.
  String? restrictionReason;
  DateTime? blockedUntil;

  /// Set when the person asked to delete the account: the day it goes.
  DateTime? deletionDueOn;
  final DateTime createdAt;

  /// The codes of the consents the person gave (see [SampleWorld]).
  final Set<String> grantedConsents;
}

/// Holds the [SampleIdentity] that is signed in, or none. The sample data
/// sources of a module whose real data source replaced the sample one stop
/// using it; the other modules' samples carry on.
@singleton
class SampleWorld {
  /// The consent codes of the sample data.
  static const termsConsent = 'terms_of_service';
  static const privacyConsent = 'privacy_policy';
  static const updatesConsent = 'product_updates';
  static const diagnosticsConsent = 'diagnostics';

  /// The signed-in person; null when signed out. Set it to sign in or out.
  SampleIdentity? current;
}
