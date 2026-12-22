import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_draft.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class UpdateProfileDraftParams extends Equatable {
  const UpdateProfileDraftParams({
    required this.saved,
    required this.draft,
    required this.name,
  });

  final EditableProfile saved;
  final EditableProfile draft;
  final String name;

  @override
  List<Object?> get props => [saved, draft, name];
}

/// The draft after the name on screen changed, compared with the saved
/// profile.
@lazySingleton
class UpdateProfileDraftUseCase
    extends UseCase<ProfileDraft, UpdateProfileDraftParams> {
  const UpdateProfileDraftUseCase();

  @override
  FutureEither<ProfileDraft> call(UpdateProfileDraftParams params) async {
    final value = params.draft.copyWith(displayName: params.name);
    // The saved profile is the data model, so compare the name, not the type.
    return Right(
      ProfileDraft(
        value: value,
        dirty: value.displayName != params.saved.displayName,
      ),
    );
  }
}
