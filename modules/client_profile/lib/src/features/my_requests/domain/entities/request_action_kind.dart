/// What a request offers to do in its current state (BRQ-02 S8 step 4;
/// `RequestAction.kind` of the contract).
enum RequestActionKind {
  /// Cancel a join request.
  cancelJoinRequest,

  /// Download a ready data export.
  downloadExport,

  /// Open the reasoned reply to a report.
  openReply,

  /// Appeal a decision within the appeal window.
  appeal,
}
