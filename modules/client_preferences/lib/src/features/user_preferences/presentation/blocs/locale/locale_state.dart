part of 'locale_bloc.dart';

@freezed
sealed class LocaleState with _$LocaleState {
  const factory LocaleState({
    /// The language the app shows; null follows the device. It changes only
    /// once the choice is stored: every request reads the stored language, so
    /// whoever reloads on this change gets the new one.
    String? languageCode,

    /// The choice being stored while [status] is loading; null is "system
    /// default".
    String? pendingLanguageCode,
    @Default(StateStatus.initial()) StateStatus status,
  }) = _LocaleState;
}
