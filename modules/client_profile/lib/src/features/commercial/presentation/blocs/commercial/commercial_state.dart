part of 'commercial_bloc.dart';

@freezed
sealed class CommercialState with _$CommercialState {
  const factory CommercialState({
    /// The value being saved; the switch shows it meanwhile.
    bool? saving,

    /// The last failed change, shown once.
    Failure? failure,
    @Default(0) int failureSerial,
  }) = _CommercialState;
}
