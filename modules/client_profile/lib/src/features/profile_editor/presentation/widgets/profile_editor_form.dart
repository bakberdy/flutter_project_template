import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:client_profile/src/features/profile_editor/domain/rules/display_name_rule.dart';
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The fields of the profile editor; Save is in the app bar.
class ProfileEditorForm extends StatefulWidget {
  const ProfileEditorForm({
    required this.data,
    required this.draft,
    required this.saving,
    this.nameError,
    super.key,
  });

  final ProfileEditorData data;
  final EditableProfile draft;
  final bool saving;
  final String? nameError;

  /// The language chips, in the order of the own profile.
  static const languageCodes = ['ru', 'kk', 'en', 'other'];

  @override
  State<ProfileEditorForm> createState() => _ProfileEditorFormState();
}

class _ProfileEditorFormState extends State<ProfileEditorForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.displayName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Sends one toggle event for every value that was added or removed.
  void _toggleChanged({
    required List<String> before,
    required List<String> after,
    required ProfileEditorEvent Function(String value, {required bool selected})
    toEvent,
  }) {
    final bloc = context.read<ProfileEditorBloc>();
    for (final value in after.where((value) => !before.contains(value))) {
      bloc.add(toEvent(value, selected: true));
    }
    for (final value in before.where((value) => !after.contains(value))) {
      bloc.add(toEvent(value, selected: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ProfileEditorBloc>();
    final draft = widget.draft;
    final languageLabels = {
      'ru': l10n.ownProfileLanguageRu,
      'kk': l10n.ownProfileLanguageKk,
      'en': l10n.ownProfileLanguageEn,
      'other': l10n.ownProfileLanguageOther,
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Tapping outside a field hides the keyboard; not an action to
      // announce.
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        padding: const EdgeInsets.all(DsSpacing.spacing16),
        children: [
          DsTextField(
            label: l10n.profileEditorNameLabel,
            controller: _name,
            required: true,
            helperText: l10n.profileEditorNameHelper(
              DisplayNameRule.minLength,
              DisplayNameRule.maxLength,
            ),
            errorText: widget.nameError,
            maxLength: DisplayNameRule.maxLength,
            showCounter: true,
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            onChanged: (name) => bloc.add(ProfileEditorEvent.nameChanged(name)),
          ),
          if (widget.data.categories.isNotEmpty) ...[
            const SizedBox(height: DsSpacing.spacing24),
            DsMultiSelect<String>(
              label: l10n.profileEditorInterestsTitle,
              addLabel: l10n.profileEditorAdd,
              doneLabel: l10n.profileEditorDone,
              useRootNavigator: true,
              options: [
                for (final category in widget.data.categories)
                  DsSelectOption(value: category.id, label: category.name),
              ],
              values: draft.interestIds,
              onChanged: widget.saving
                  ? null
                  : (ids) => _toggleChanged(
                      before: draft.interestIds,
                      after: ids,
                      toEvent: (id, {required selected}) =>
                          ProfileEditorEvent.interestToggled(
                            id: id,
                            selected: selected,
                          ),
                    ),
            ),
          ],
          const SizedBox(height: DsSpacing.spacing24),
          DsMultiSelect<String>(
            label: l10n.profileEditorLanguagesTitle,
            addLabel: l10n.profileEditorAdd,
            doneLabel: l10n.profileEditorDone,
            useRootNavigator: true,
            options: [
              for (final code in ProfileEditorForm.languageCodes)
                DsSelectOption(
                  value: code,
                  label: languageLabels[code] ?? code,
                ),
            ],
            values: draft.languages,
            onChanged: widget.saving
                ? null
                : (codes) => _toggleChanged(
                    before: draft.languages,
                    after: codes,
                    toEvent: (code, {required selected}) =>
                        ProfileEditorEvent.languageToggled(
                          code: code,
                          selected: selected,
                        ),
                  ),
          ),
          const SizedBox(height: DsSpacing.spacing24),
          DsSelectField<String>(
            label: l10n.profileEditorCityLabel,
            required: true,
            useRootNavigator: true,
            value: draft.cityId,
            options: [
              for (final city in widget.data.cities)
                DsSelectOption(value: city.id, label: city.name),
            ],
            onChanged: widget.saving
                ? null
                : (cityId) {
                    if (cityId != null) {
                      bloc.add(ProfileEditorEvent.cityChanged(cityId));
                    }
                  },
          ),
        ],
      ),
    );
  }
}
