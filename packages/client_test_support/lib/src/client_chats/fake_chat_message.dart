/// A stored message of a fake chat: a member's text, a moderator's removal
/// or a system line.
class FakeChatMessage {
  FakeChatMessage({
    required this.id,
    required this.createdAt,
    this.kind = 'user',
    this.authorId,
    this.authorName = '',
    this.authorIsOrganizer = false,
    this.text = '',
  });

  final String id;
  final DateTime createdAt;

  /// `user`, `removed_by_moderator` or `system` (contract `ChatMessage`).
  String kind;
  final String? authorId;
  final String authorName;
  final bool authorIsOrganizer;
  final String text;

  bool get containsLink => RegExp('https?://').hasMatch(text);

  /// The contract's `ChatMessage`, as [viewerId] receives it.
  Map<String, Object?> toJson(String? viewerId) => {
    'message_id': id,
    'created_at': createdAt.toUtc().toIso8601String(),
    'kind': kind,
    'is_own': authorId != null && authorId == viewerId,
    if (kind == 'user') ...{
      'author': {'user_id': authorId, 'display_name': authorName},
      'author_is_organizer': authorIsOrganizer,
      'text': text,
      'contains_link': containsLink,
    },
    if (kind == 'system') 'text': text,
  };
}
