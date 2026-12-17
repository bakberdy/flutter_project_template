/// What an appeal is filed against (`ReportAppealSubjectType`, BRQ-11 S2
/// step 3, S4).
enum AppealSubject {
  /// The reasoned reply to the user's own report (within 14 days).
  caseReply,

  /// A moderation action against the user (warning, restriction, ban ...).
  moderationDecision,

  /// An automated measure (Approval-only joining, invitation cooldown,
  /// event auto-hide).
  automatedDecision,
}
