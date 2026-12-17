import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/analytics/settings_events.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_kind.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent_state.dart';
import 'package:client_preferences/src/features/user_preferences/domain/repositories/settings_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class SetConsentParams extends Equatable {
  const SetConsentParams({
    required this.kind,
    required this.granted,
    required this.current,
  });

  final ConsentKind kind;
  final bool granted;

  /// The consent as shown, for the document versions to record.
  final ConsentState current;

  @override
  List<Object?> get props => [kind, granted, current];
}

/// Records a change of the location (C2) or marketing (C5) consent
/// (BRQ-02 S4 step 2, R6): a new consent record with the document versions
/// in force. Withdrawing needs no versions. A change that does not change
/// the state sends nothing.
@lazySingleton
class SetConsentUseCase extends UseCase<ConsentState, SetConsentParams> {
  SetConsentUseCase(this._repository);

  final SettingsRepository _repository;

  @override
  FutureEither<ConsentState> call(SetConsentParams params) async {
    if (params.current.granted == params.granted) {
      return Right(params.current);
    }
    final result = await _repository.recordConsent(
      kind: params.kind,
      granted: params.granted,
      current: params.current,
    );
    result.fold(
      (failure) => unawaited(
        Analytics.track(SettingsUseCaseEvent.failure('consent', failure)),
      ),
      (_) {},
    );
    return result;
  }
}
