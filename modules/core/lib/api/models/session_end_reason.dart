/// Why a signed-in session ended (BRQ-01 A18, A19), read from the
/// `details.error_code` of the refresh response (contract
/// `auth_refresh_token`).
enum SessionEndReason {
  /// The refresh token is invalid or expired, there is none, or the refresh
  /// failed for another reason that is not a connection problem:
  /// `SESSION_EXPIRED`, `REFRESH_TOKEN_INVALID`. The user may sign in again.
  expired,

  /// The session was ended from another device: `SESSION_REVOKED`.
  revoked;

  /// The reason for a backend error code; every code other than
  /// `SESSION_REVOKED` ends the session as [expired].
  static SessionEndReason fromErrorCode(String? errorCode) =>
      errorCode == 'SESSION_REVOKED' ? revoked : expired;
}
