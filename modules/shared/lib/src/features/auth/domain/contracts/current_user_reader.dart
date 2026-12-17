/// Reads the id and the name of the signed-in user, or null for a guest.
///
/// Screens that need it as an argument (the event form owner, the scanner,
/// the private invite) read it here instead of taking it through a path. The
/// client app provides it (`RepositoryProvider`).
abstract interface class CurrentUserReader {
  /// The signed-in user's id; null for a guest.
  String? get userId;

  /// The signed-in user's display name; null for a guest or while unknown.
  String? get displayName;
}
