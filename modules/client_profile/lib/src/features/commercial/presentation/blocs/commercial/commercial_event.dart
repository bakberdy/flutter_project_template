part of 'commercial_bloc.dart';

@freezed
sealed class CommercialEvent with _$CommercialEvent {
  /// The switch was turned on or off.
  const factory CommercialEvent.changed({required bool isCommercial}) =
      _Changed;
}
