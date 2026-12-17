import 'dart:async';

import 'package:client_profile/src/features/profile_editor/domain/analytics/profile_editor_events.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Loads what the profile editor shows: the own profile. A failed load is
/// tracked once.
@lazySingleton
class LoadProfileEditorUseCase extends UseCase<EditableProfile, NoParams> {
  LoadProfileEditorUseCase(this._repository);

  final ProfileEditorRepository _repository;

  @override
  FutureEither<EditableProfile> call(NoParams params) async {
    final result = await _repository.load();
    result.fold(
      (failure) => unawaited(
        Analytics.track(ProfileEditorUseCaseEvent.loadFailure(failure)),
      ),
      (_) {},
    );
    return result;
  }
}
