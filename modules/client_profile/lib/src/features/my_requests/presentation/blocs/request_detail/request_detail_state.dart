part of 'request_detail_bloc.dart';

@freezed
sealed class RequestDetailState with _$RequestDetailState {
  const factory RequestDetailState({
    @Default(StateStatus.initial()) StateStatus status,

    /// The request; null until loaded.
    RequestDetail? detail,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? failure,
  }) = _RequestDetailState;
}
