/// Records the Attendance Confirmation ("I'm coming", BRQ-08 S2 step 1) of
/// the signed-in user for an event, for modules that do not own the
/// participation (the N6 push action, Story 110.3). The events module
/// implements it.
abstract interface class AttendanceConfirmer {
  /// Whether the confirmation was recorded.
  Future<bool> confirm(String eventId);
}
