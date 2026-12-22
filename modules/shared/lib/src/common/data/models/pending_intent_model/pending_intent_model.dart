import 'package:json_annotation/json_annotation.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/navigation/client_main_tab.dart';

part 'pending_intent_model.g.dart';

/// The pending intent as the device keeps it: one flat value with its saving
/// time. `PendingIntent` is sealed, so the model holds the fields of every
/// kind instead of extending it, and [toEntity] gives the intent back.
@JsonSerializable()
class PendingIntentModel {
  const PendingIntentModel({
    required this.kind,
    required this.savedAt,
    this.tab,
    this.type,
    this.argument,
  });

  factory PendingIntentModel.fromEntity(
    PendingIntent intent, {
    required DateTime savedAt,
  }) => switch (intent) {
    PendingTabDestination(:final tab) => PendingIntentModel(
      kind: tabKind,
      savedAt: savedAt,
      tab: tab,
    ),
    PendingAction(:final type, :final argument) => PendingIntentModel(
      kind: actionKind,
      savedAt: savedAt,
      type: type,
      argument: argument,
    ),
  };

  factory PendingIntentModel.fromJson(Map<String, dynamic> json) =>
      _$PendingIntentModelFromJson(json);

  static const tabKind = 'tab';
  static const actionKind = 'action';

  final String kind;
  final DateTime savedAt;

  /// The tab of a [tabKind] value.
  final ClientMainTab? tab;

  /// The action type of an [actionKind] value, with its [argument].
  final String? type;
  final String? argument;

  /// The saved intent; null for an unknown kind or a value without the
  /// fields of its kind.
  PendingIntent? toEntity() => switch ((kind, tab, type)) {
    (tabKind, final tab?, _) => PendingDestination.tab(tab),
    (actionKind, _, final type?) => PendingAction(
      type: type,
      argument: argument,
    ),
    _ => null,
  };

  Map<String, dynamic> toJson() => _$PendingIntentModelToJson(this);
}
