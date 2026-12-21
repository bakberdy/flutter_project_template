import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/rules/display_name_rule.dart';
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The field of the profile editor; Save is in the app bar, and Done on the
/// keyboard saves too ([onSubmit]). When a save brings a name error, the
/// field takes the focus.
class ProfileEditorForm extends StatefulWidget {
  const ProfileEditorForm({
    required this.draft,
    required this.saving,
    this.nameError,
    this.onSubmit,
    super.key,
  });

  final EditableProfile draft;
  final bool saving;
  final String? nameError;

  /// Saves the draft; null while there is nothing to save.
  final VoidCallback? onSubmit;

  @override
  State<ProfileEditorForm> createState() => _ProfileEditorFormState();
}

class _ProfileEditorFormState extends State<ProfileEditorForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.displayName,
  );

  final _form = GlobalKey<DsFormScopeState>();

  @override
  void didUpdateWidget(ProfileEditorForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nameError == null && widget.nameError != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _form.currentState?.focusFirstError(),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ProfileEditorBloc>();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Tapping outside a field hides the keyboard; not an action to
      // announce.
      excludeFromSemantics: true,
      onTap: () => FocusScope.of(context).unfocus(),
      child: DsFormScope(
        key: _form,
        onSubmit: widget.onSubmit,
        child: ListView(
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          children: [
            DsContentWidth.form(
              child: DsTextField(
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
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autocorrect: false,
                autofillHints: const [AutofillHints.name],
                onChanged: (name) =>
                    bloc.add(ProfileEditorEvent.nameChanged(name)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
