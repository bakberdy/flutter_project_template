part of 'support_contact_bloc.dart';

@freezed
sealed class SupportContactState with _$SupportContactState {
  const factory SupportContactState({
    /// The screen's status; an error is a failure to open the contact.
    @Default(StateStatus.initial()) StateStatus status,

    /// The configured contact; null hides the entry.
    SupportContact? contact,

    /// The Contact support button.
    @Default(ButtonStatus.disabled) ButtonStatus contactButton,
  }) = _SupportContactState;
}
