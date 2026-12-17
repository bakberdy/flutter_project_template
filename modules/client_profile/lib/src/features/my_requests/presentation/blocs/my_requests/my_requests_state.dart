part of 'my_requests_bloc.dart';

@freezed
sealed class MyRequestsState with _$MyRequestsState {
  const factory MyRequestsState({
    @Default(RequestGroupFilter.active) RequestGroupFilter group,

    /// The last loaded list of each chip; absent until it loaded once.
    @Default(<RequestGroupFilter, List<RequestItem>>{})
    Map<RequestGroupFilter, List<RequestItem>> lists,
    @Default(StateStatus.initial()) StateStatus status,

    /// The last failed load of the chip [group]. Kept while a retry runs, so
    /// the error view stays on screen with Retry loading; cleared by a
    /// successful load or a chip change.
    Failure? failure,
  }) = _MyRequestsState;
}
