import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The full-screen state shown when access to the photo library or the camera
/// is denied: why access is needed, "Open settings", and a way back. The
/// profile is unchanged. It shows no state of its own, so "Open settings"
/// calls its use case directly.
@RoutePage()
class PhotoAccessDeniedScreen extends StatelessWidget {
  const PhotoAccessDeniedScreen({super.key});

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
          onPrimaryAction: () => unawaited(
            context.di<OpenAppSettingsUseCase>()(const NoParams()),
          ),
          secondaryActionLabel: l10n.dismiss,
          onSecondaryAction: () => unawaited(context.router.maybePop()),
        ),
      ),
    );
  }
}
