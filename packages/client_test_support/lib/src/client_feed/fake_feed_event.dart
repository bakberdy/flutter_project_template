/// One event the fake server holds, as far as a feed card shows it
/// (BRQ-03 S1.4, 4.7). A test seeds a list of these on
/// `FakeFeedRemoteDataSource`.
class FakeFeedEvent {
  const FakeFeedEvent({
    required this.id,
    required this.title,
    required this.startAt,
    this.description = '',
    this.state = 'published',
    this.isPublic = true,
    this.timeGroup = 'later',
    this.cityId = 'city-almaty',
    this.cityName = 'Almaty',
    this.categoryId = 'cat-sport',
    this.categoryName = 'Sport',
    this.districtName,
    this.locationLabel,
    this.capacity = 10,
    this.joinedCount = 2,
    this.isFull = false,
    this.restrictionLabel,
    this.organizerId = 'organizer-1',
    this.organizerName = 'Aigerim',
    this.organizerCommercial = false,
    this.organizerEventsCreated = 5,
    this.organizerAttendancePercent,
    this.languages = const ['ru'],
    this.viewerParticipation,
    this.viewerWaitlistPosition,
    this.viewerSaved = false,
  });

  final String id;
  final String title;
  final DateTime startAt;
  final String description;

  /// `published`, `cancelled`, `hidden`, `draft` ... The server never puts
  /// anything but a published, public event into the feed (BRQ-03 R1, R2).
  final String state;

  /// False for a private event: never in the feed or the search (R2).
  final bool isPublic;

  /// `today`, `tomorrow`, `this_weekend` or `later`.
  final String timeGroup;
  final String cityId;
  final String cityName;
  final String categoryId;
  final String categoryName;
  final String? districtName;
  final String? locationLabel;
  final int capacity;

  /// Joined people, the organizer excluded.
  final int joinedCount;
  final bool isFull;
  final String? restrictionLabel;
  final String organizerId;
  final String organizerName;
  final bool organizerCommercial;
  final int organizerEventsCreated;

  /// Null before the organizer has 3 recorded events (BRQ-02 R3).
  final int? organizerAttendancePercent;

  /// Event languages (`kk`, `ru`, `en`).
  final List<String> languages;

  /// What the signed-in viewer is on this event: `going`, `pending` or null.
  final String? viewerParticipation;
  final int? viewerWaitlistPosition;
  final bool viewerSaved;

  FakeFeedEvent copyWith({
    String? state,
    bool? isPublic,
    bool? isFull,
    String? viewerParticipation,
    int? viewerWaitlistPosition,
    bool? viewerSaved,
  }) => FakeFeedEvent(
    id: id,
    title: title,
    startAt: startAt,
    description: description,
    state: state ?? this.state,
    isPublic: isPublic ?? this.isPublic,
    timeGroup: timeGroup,
    cityId: cityId,
    cityName: cityName,
    categoryId: categoryId,
    categoryName: categoryName,
    districtName: districtName,
    locationLabel: locationLabel,
    capacity: capacity,
    joinedCount: joinedCount,
    isFull: isFull ?? this.isFull,
    restrictionLabel: restrictionLabel,
    organizerId: organizerId,
    organizerName: organizerName,
    organizerCommercial: organizerCommercial,
    organizerEventsCreated: organizerEventsCreated,
    organizerAttendancePercent: organizerAttendancePercent,
    languages: languages,
    viewerParticipation: viewerParticipation ?? this.viewerParticipation,
    viewerWaitlistPosition:
        viewerWaitlistPosition ?? this.viewerWaitlistPosition,
    viewerSaved: viewerSaved ?? this.viewerSaved,
  );
}
