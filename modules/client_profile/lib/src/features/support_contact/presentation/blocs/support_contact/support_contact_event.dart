part of 'support_contact_bloc.dart';

@freezed
sealed class SupportContactEvent with _$SupportContactEvent {
  /// The screen opened: read the configured contact.
  const factory SupportContactEvent.started() = _Started;

  /// Contact support was pressed.
  const factory SupportContactEvent.contactPressed() = _ContactPressed;
}
