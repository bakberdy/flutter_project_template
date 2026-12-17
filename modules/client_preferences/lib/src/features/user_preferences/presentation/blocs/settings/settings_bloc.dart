import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/settings_data.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_settings_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_consent_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_feed_personalized_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'settings_bloc.freezed.dart';
part 'settings_event.dart';
part 'settings_state.dart';

/// Feed mode and consents of the Settings screen (BRQ-02 S4 step 2, R6).
/// Maps events to states; each event calls one use case. A control is
/// inert while its own change is being saved.
@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._load, this._setFeed, this._setConsent)
    : super(const SettingsState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_FeedChanged>(_onFeed);
    on<_ConsentChanged>(_onConsent);
  }

  final LoadSettingsUseCase _load;
  final SetFeedPersonalizedUseCase _setFeed;
  final SetConsentUseCase _setConsent;

  Future<void> _onStarted(_Started event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(loadStatus: const StateStatus.loading()));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: StateStatus.error(failure),
          loadFailure: failure,
        ),
      ),
      (data) => emit(
        state.copyWith(
          loadStatus: const StateStatus.success(),
          data: data,
          loadFailure: null,
        ),
      ),
    );
  }

  Future<void> _onFeed(_FeedChanged event, Emitter<SettingsState> emit) async {
    final data = state.data;
    if (data == null ||
        state.saving.contains(SettingsChange.feed) ||
        data.feedPersonalized == event.personalized) {
      return;
    }
    emit(state.copyWith(saving: {...state.saving, SettingsChange.feed}));
    final result = await _setFeed(event.personalized);
    final saving = {...state.saving}..remove(SettingsChange.feed);
    result.fold(
      (failure) => emit(_failed(state.copyWith(saving: saving), failure)),
      (_) => emit(
        state.copyWith(
          saving: saving,
          data: state.data?.copyWith(feedPersonalized: event.personalized),
        ),
      ),
    );
  }

  Future<void> _onConsent(
    _ConsentChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final data = state.data;
    final change = switch (event.kind) {
      ConsentKind.location => SettingsChange.location,
      ConsentKind.marketing => SettingsChange.marketing,
    };
    if (data == null || state.saving.contains(change)) return;
    emit(state.copyWith(saving: {...state.saving, change}));
    final result = await _setConsent(
      SetConsentParams(
        kind: event.kind,
        granted: event.granted,
        current: data.consent(event.kind),
      ),
    );
    final saving = {...state.saving}..remove(change);
    result.fold(
      (failure) => emit(_failed(state.copyWith(saving: saving), failure)),
      (consent) => emit(
        state.copyWith(
          saving: saving,
          data: _with(state.data ?? data, event.kind, consent),
        ),
      ),
    );
  }

  SettingsState _failed(SettingsState base, Failure failure) => base.copyWith(
    saveFailure: failure,
    failureSerial: base.failureSerial + 1,
  );

  SettingsData _with(
    SettingsData data,
    ConsentKind kind,
    ConsentState consent,
  ) => switch (kind) {
    ConsentKind.location => data.copyWith(location: consent),
    ConsentKind.marketing => data.copyWith(marketing: consent),
  };
}
