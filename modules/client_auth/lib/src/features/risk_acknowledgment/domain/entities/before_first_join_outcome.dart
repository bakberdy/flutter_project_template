/// How the checks before the first join ended.
enum BeforeFirstJoinOutcome {
  /// Phone verified and acknowledgment current: the join may continue.
  cleared,

  /// The person backed out of the phone verification or declined the
  /// acknowledgment (BRQ-01 A21): the join is not completed.
  declined,
}
