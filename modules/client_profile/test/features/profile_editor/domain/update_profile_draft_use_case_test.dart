import 'package:client_profile/src/features/profile_editor/domain/entities/profile_draft.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/update_profile_draft_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/profile_editor_fixtures.dart';

void main() {
  const update = UpdateProfileDraftUseCase();

  test('a different name is a dirty draft', () async {
    final draft = await update(
      const UpdateProfileDraftParams(
        saved: savedProfile,
        draft: savedProfile,
        name: 'Aida',
      ),
    );

    expect(
      draft.toOption().toNullable(),
      ProfileDraft(
        value: savedProfile.copyWith(displayName: 'Aida'),
        dirty: true,
      ),
    );
  });

  test('the saved name again is a clean draft', () async {
    final edited = savedProfile.copyWith(displayName: 'Aida');

    final draft = await update(
      UpdateProfileDraftParams(
        saved: savedProfile,
        draft: edited,
        name: savedProfile.displayName,
      ),
    );

    expect(
      draft.toOption().toNullable(),
      const ProfileDraft(value: savedProfile, dirty: false),
    );
  });
}
