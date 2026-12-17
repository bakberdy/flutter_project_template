/// The ids in the owning modules a request action needs (`RequestRefs`).
class RequestActionRefs {
  const RequestActionRefs({
    this.eventId,
    this.participationId,
    this.exportId,
    this.caseId,
    this.decisionId,
  });

  final String? eventId;
  final String? participationId;
  final String? exportId;
  final String? caseId;
  final String? decisionId;
}
