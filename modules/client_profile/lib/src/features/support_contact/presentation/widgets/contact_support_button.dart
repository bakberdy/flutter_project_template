import 'dart:async';

import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/support_contact/presentation/blocs/support_contact/support_contact_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Contact support" as a text button: shown only when the app has a support
/// contact, and a Snackbar when the contact cannot be opened.
class ContactSupportButton extends StatelessWidget {
  const ContactSupportButton({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<SupportContactBloc>()
          ..add(const SupportContactEvent.started()),
    child: const _ContactSupportButtonView(),
  );
}

class _ContactSupportButtonView extends StatelessWidget
    with UiFailureHandlerMixin {
  const _ContactSupportButtonView();

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SupportContactBloc, SupportContactState>(
        listenWhen: (previous, current) =>
            previous.status != current.status && current.status.isError,
        listener: (context, state) {
          if (state.status case ErrorStateStatus(:final failure)) {
            unawaited(
              handleFailure(
                failure,
                context,
                message: context.l10n.accountRestrictedContactFailed,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.contact == null) return const SizedBox.shrink();
          final status = state.contactButton;
          return DsButton(
            label: context.l10n.accountRestrictedContactSupport,
            type: DsButtonType.text,
            loading: status.isLoading,
            onPressed: status.isEnabled
                ? () => context.read<SupportContactBloc>().add(
                    const SupportContactEvent.contactPressed(),
                  )
                : null,
          );
        },
      );
}
