import 'dart:async';

import 'package:brand/brand_config.dart';
import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/presentation/blocs/push_prompt_bloc.dart';
import 'package:core/core.dart' show sl;
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Above the notification list: the explanation shown
/// before the OS permission dialog, or one banner on how to turn push on
/// when it is off in the OS. Checked again when the app returns from the
/// system settings. Shows nothing without its bloc in the container (a test
/// shell).
class PushPromptBanner extends StatelessWidget {
  const PushPromptBanner({super.key});

  @override
  Widget build(BuildContext context) => !sl.isRegistered<PushPromptBloc>()
      ? const SizedBox.shrink()
      : BlocProvider(
          create: (context) =>
              context.di<PushPromptBloc>()..add(const PushPromptChecked()),
          child: const _PromptBody(),
        );
}

class _PromptBody extends StatefulWidget {
  const _PromptBody();

  @override
  State<_PromptBody> createState() => _PromptBodyState();
}

class _PromptBodyState extends State<_PromptBody>
    with WidgetsBindingObserver, UiFailureHandlerMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<PushPromptBloc>().add(const PushPromptChecked());
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PushPromptBloc, PushPromptState>(
        listenWhen: (previous, current) =>
            previous.settingsFailure == null && current.settingsFailure != null,
        listener: (context, state) {
          final failure = state.settingsFailure;
          if (failure == null) return;
          unawaited(
            handleFailure(
              failure,
              context,
              message: context.l10n.pushSettingsNotOpened,
            ),
          );
        },
        builder: (context, state) {
          final l10n = context.l10n;
          final bloc = context.read<PushPromptBloc>();
          const padding = EdgeInsets.fromLTRB(
            DsSpacing.spacing16,
            0,
            DsSpacing.spacing16,
            DsSpacing.spacing8,
          );
          return switch (state.prompt) {
            PushPrompt.none => const SizedBox.shrink(),
            PushPrompt.explain => Padding(
              padding: padding,
              child: DsBanner(
                title: l10n.pushExplainTitle,
                message: l10n.pushExplainMessage(BrandConfig.appName),
                icon: DsIcons.bell,
                primaryActionLabel: l10n.pushExplainEnable,
                primaryActionLoading: state.enableButton.isLoading,
                onPrimaryAction: state.enableButton.isEnabled
                    ? () => bloc.add(const PushEnablePressed())
                    : null,
                secondaryActionLabel: l10n.pushExplainLater,
                onSecondaryAction: state.dismissButton.isEnabled
                    ? () => bloc.add(const PushPromptDismissed())
                    : null,
              ),
            ),
            PushPrompt.denied => Padding(
              padding: padding,
              child: DsBanner(
                title: l10n.pushDeniedTitle,
                message: l10n.pushDeniedMessage,
                tone: DsBannerTone.warning,
                primaryActionLabel: l10n.pushDeniedOpenSettings,
                primaryActionLoading: state.settingsButton.isLoading,
                onPrimaryAction: state.settingsButton.isEnabled
                    ? () => bloc.add(const PushSettingsPressed())
                    : null,
                onClose: state.dismissButton.isEnabled
                    ? () => bloc.add(const PushPromptDismissed())
                    : null,
              ),
            ),
          };
        },
      );
}
