/// What a report is about (BRQ-11 4.7, A12). The images are identified by
/// their media id.
enum ReportTargetKind {
  event,
  user,
  avatar,
  coverPhoto,
  photo,
  message,

  /// The app itself ("Report a problem" in Settings); no target id.
  platform,
}
