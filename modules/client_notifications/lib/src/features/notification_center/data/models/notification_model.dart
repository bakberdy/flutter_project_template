/// One notification as a data source reports it, with its texts already in
/// the language that was asked for.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.kind,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.targetType,
    this.targetValue,
  });

  final String id;

  /// The code of the kind, for example `security`. An unknown code is read as
  /// the general kind.
  final String kind;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  /// Where the notification leads; null when it leads nowhere.
  final String? targetType;
  final String? targetValue;
}

/// One page of the list, newest first.
class NotificationPageModel {
  const NotificationPageModel({required this.items, this.nextCursor});

  final List<NotificationModel> items;

  /// The cursor of the next page; null on the last page.
  final String? nextCursor;
}
