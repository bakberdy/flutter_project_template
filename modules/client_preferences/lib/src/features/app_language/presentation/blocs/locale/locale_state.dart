part of 'locale_bloc.dart';

@freezed
sealed class LocaleState with _$LocaleState {
  const factory LocaleState({
    /// The language the app shows; null follows the device. It changes only
    /// once the choice is stored: every request reads the stored language, so
    /// whoever reloads on this change gets the new one.
    String? languageCode,

    @Default(StateStatus.initial()) StateStatus status,

    /// One button per language row, keyed by its code (null is "system
    /// default"). The chosen row is disabled; while a choice is stored its
    /// row loads and the others are disabled.
    @Default(<String?, ButtonStatus>{})
    Map<String?, ButtonStatus> languageButtons,
  }) = _LocaleState;
}
