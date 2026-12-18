/// Why a signed-in session ended.
enum SessionEndReason {
  /// The refresh token is invalid or expired, there is none, or the refresh
  /// failed for another reason that is not a connection problem. The user may
  /// sign in again.
  expired,

  /// The session was ended from another device.
  revoked,
}
