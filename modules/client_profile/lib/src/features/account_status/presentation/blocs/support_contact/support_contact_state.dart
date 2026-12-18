part of 'support_contact_cubit.dart';

@freezed
sealed class SupportContactState with _$SupportContactState {
  const factory SupportContactState({
    /// The configured contact; null hides the entry.
    SupportContact? contact,

    /// The last failure to open it; [failureSerial] tells a new one from the
    /// same.
    Failure? failure,
    @Default(0) int failureSerial,
  }) = _SupportContactState;
}
