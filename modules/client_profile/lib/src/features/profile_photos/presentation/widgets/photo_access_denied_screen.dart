import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The full-screen state shown when access to the photo library or the camera
/// is denied: why access is needed, "Open settings", and a way back. The
/// profile is unchanged.
class PhotoAccessDeniedScreen extends StatelessWidget {
  const PhotoAccessDeniedScreen({required this.onOpenSettings, super.key});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: DsAppBar(title: l10n.photoAccessTitle),
      body: SafeArea(
        child: DsAnswerPage(
          status: DsAnswerPageStatus.empty,
          illustration: StatusIllustration.empty,
          title: l10n.photoAccessTitle,
          description: l10n.photoAccessDescription,
          primaryActionLabel: l10n.photoAccessOpenSettings,
          onPrimaryAction: onOpenSettings,
          secondaryActionLabel: l10n.dismiss,
          onSecondaryAction: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}
