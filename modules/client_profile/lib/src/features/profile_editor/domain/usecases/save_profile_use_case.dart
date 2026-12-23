import 'dart:async';

import 'package:client_profile/src/features/profile_editor/domain/analytics/profile_editor_events.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/repositories/profile_editor_repository.dart';
import 'package:client_profile/src/features/profile_editor/domain/rules/display_name_rule.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Saves the edited profile. The name is checked first (2–40 characters
/// after trimming): an invalid name sends nothing and returns a
/// [DisplayNameFailure]. A failed save is tracked once, without any profile
/// value.
@lazySingleton
class SaveProfileUseCase extends UseCase<EditableProfile, EditableProfile> {
  SaveProfileUseCase(this._repository);

  final ProfileEditorRepository _repository;

  @override
  FutureEither<EditableProfile> call(EditableProfile params) async {
    final length = DisplayNameRule.lengthOf(params.displayName.trim());
    if (length < DisplayNameRule.minLength) {
      return Left(
        DisplayNameTooShortFailure(
          minLength: DisplayNameRule.minLength,
          source: '$runtimeType',
        ),
      );
    }
    if (length > DisplayNameRule.maxLength) {
      return Left(
        DisplayNameTooLongFailure(
          maxLength: DisplayNameRule.maxLength,
          source: '$runtimeType',
        ),
      );
    }
    final result = await _repository.save(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(ProfileEditorUseCaseEvent.saveFailure(failure)),
      ),
      (_) {},
    );
    return result;
  }
}
