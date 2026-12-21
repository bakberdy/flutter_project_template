import 'package:client_profile/src/features/profile_editor/domain/entities/profile_draft.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/update_profile_draft_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/profile_editor_fixtures.dart';

void main() {
  const update = UpdateProfileDraftUseCase();

  test('a different name is a dirty draft', () {
    final draft = update(
      saved: savedProfile,
      draft: savedProfile,
      name: 'Aida',
    );

    expect(
      draft,
      ProfileDraft(
        value: savedProfile.copyWith(displayName: 'Aida'),
        dirty: true,
      ),
    );
  });

  test('the saved name again is a clean draft', () {
    final edited = savedProfile.copyWith(displayName: 'Aida');

    final draft = update(
      saved: savedProfile,
      draft: edited,
      name: savedProfile.displayName,
    );

    expect(draft, const ProfileDraft(value: savedProfile, dirty: false));
  });
}
