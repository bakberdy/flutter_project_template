/// The switch of one kind of notification as a data source reports it.
class NotificationSettingModel {
  const NotificationSettingModel({
    required this.kind,
    required this.enabled,
    required this.canDisable,
  });

  /// The code of the kind, for example `security`.
  final String kind;
  final bool enabled;

  /// False for a kind the user cannot switch off.
  final bool canDisable;
}
