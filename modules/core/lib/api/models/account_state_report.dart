import 'package:equatable/equatable.dart';

/// What the API layer learned about the state of the signed-in account
/// (BRQ-01 A19, Story 101.6) and reports to the app, which owns what to
/// show for it.
sealed class AccountStateReport extends Equatable {
  const AccountStateReport();
}

/// A suspended or banned account: from the `account_restriction` of a
/// refresh response ([blockedOperation] false) or from an
/// `ACCOUNT_SUSPENDED` / `ACCOUNT_BANNED` answer to an operation the
/// restricted session may not use ([blockedOperation] true).
final class AccountRestrictionReport extends AccountStateReport {
  const AccountRestrictionReport({
    required this.banned,
    this.blockedUntil,
    this.statusReason,
    this.appealCaseId,
    this.blockedOperation = false,
  });

  /// The `account_restriction` object of an auth response; null when it
  /// does not carry a known status.
  static AccountRestrictionReport? fromRestriction(Object? json) {
    if (json is! Map) return null;
    final banned = switch (json['status']) {
      'banned' => true,
      'suspended' => false,
      _ => null,
    };
    if (banned == null) return null;
    return AccountRestrictionReport(
      banned: banned,
      blockedUntil: _date(json['blocked_until']),
      statusReason: _text(json['status_reason']),
      appealCaseId: _text(json['appeal_case_id']),
    );
  }

  /// The `details` of an `ACCOUNT_SUSPENDED` / `ACCOUNT_BANNED` error.
  static AccountRestrictionReport? fromErrorDetails(Object? details) {
    if (details is! Map) return null;
    final banned = switch (details['error_code']) {
      'ACCOUNT_BANNED' => true,
      'ACCOUNT_SUSPENDED' => false,
      _ => null,
    };
    if (banned == null) return null;
    return AccountRestrictionReport(
      banned: banned,
      blockedUntil: _date(details['blocked_until']),
      statusReason: _text(details['status_reason']),
      appealCaseId: _text(details['appeal_case_id']),
      blockedOperation: true,
    );
  }

  /// A ban (otherwise a suspension).
  final bool banned;

  /// End of a suspension; null for a ban.
  final DateTime? blockedUntil;

  /// The localized reason the backend returned.
  final String? statusReason;

  /// The moderation decision the user can appeal.
  final String? appealCaseId;

  /// The report comes from an operation that was refused, so the app
  /// should refresh the user to switch to the restricted state.
  final bool blockedOperation;

  @override
  List<Object?> get props => [
    banned,
    blockedUntil,
    statusReason,
    appealCaseId,
    blockedOperation,
  ];
}

/// The account is pending deletion (`ACCOUNT_DELETION_PENDING`): the
/// session ended and sign-in is refused until [dueOn].
final class AccountDeletionPendingReport extends AccountStateReport {
  const AccountDeletionPendingReport({this.dueOn});

  /// The `details` of an `ACCOUNT_DELETION_PENDING` error; null for any
  /// other code.
  static AccountDeletionPendingReport? fromErrorDetails(Object? details) {
    if (details is! Map ||
        details['error_code'] != 'ACCOUNT_DELETION_PENDING') {
      return null;
    }
    return AccountDeletionPendingReport(
      dueOn: _date(details['deletion_due_on']),
    );
  }

  /// The date the account will be deleted.
  final DateTime? dueOn;

  @override
  List<Object?> get props => [dueOn];
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;
