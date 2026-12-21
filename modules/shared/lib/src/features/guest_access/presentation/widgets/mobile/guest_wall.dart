import 'dart:async';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:core/core.dart' show StateStatusX;
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/domain/entities/pending_intent.dart';
import 'package:shared/src/common/extensions/di_context_x.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/navigation/paths/client_preferences_paths.dart';
import 'package:shared/src/common/navigation/sign_in_entry_x.dart';
import 'package:shared/src/common/presentation/widgets/main_tab_reselection.dart';
import 'package:shared/src/features/guest_access/presentation/blocs/guest_wall/guest_wall_bloc.dart';
import 'package:shared/src/features/guest_access/presentation/widgets/common/registration_wall.dart';

/// The "Register first" page a guest sees on a protected main tab or on a
/// protected full page: [RegistrationWall]
/// with the caller's copy, no data of the protected place.
///
/// «Зарегистрироваться» and «Уже есть аккаунт? Войти» both open the sign-in
/// flow over the current screen (AC22) through `context.startSignIn`, after
/// [destination] is saved as the pending intent (by the wall's own Bloc) so
/// the same place opens after signing in. «Документы и правила» opens the legal
/// documents without signing in.
///
/// The content is centred and scrolls. It runs under the floating main
/// navigation (the shell sets `Scaffold.extendBody`), so it scrolls behind
/// the bar instead of being cut at its edge; the padding keeps it clear of
/// the status bar and lets its end scroll above the bar. Tapping the active
/// tab again scrolls it to the top ([MainTabScrollToTop] does nothing
/// outside a shell). A full page passes [backBarTitle] to get a `DsAppBar`
/// with that title and Back.
class GuestWall extends StatefulWidget {
  const GuestWall({
    required this.title,
    required this.description,
    required this.benefits,
    required this.destination,
    this.backBarTitle,
    super.key,
  });

  final String title;
  final String description;

  /// What an account unlocks; shown as static rows.
  final List<WallBenefit> benefits;

  /// Resumed after signing in or registering.
  final PendingDestination destination;

  /// The title of the app bar with Back above the wall (a protected full
  /// page); null shows no app bar (a main tab).
  final String? backBarTitle;

  @override
  State<GuestWall> createState() => _GuestWallState();
}

class _GuestWallState extends State<GuestWall> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final padding =
        MediaQuery.paddingOf(context) +
        const EdgeInsets.all(DsSpacing.spacing24);
    return BlocProvider(
      create: (context) => context.di<GuestWallBloc>(),
      child: BlocListener<GuestWallBloc, GuestWallState>(
        // The intent is saved: the flow opens.
        listenWhen: (previous, current) =>
            previous.status.isLoading && current.status.isSuccess,
        listener: (context, state) =>
            context.startSignIn(mode: state.mode ?? SignInMode.signIn),
        child: Scaffold(
          appBar: switch (widget.backBarTitle) {
            final String title => DsAppBar(title: title, showBack: true),
            null => null,
          },
          body: MainTabScrollToTop(
            controller: _scrollController,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                controller: _scrollController,
                padding: padding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      constraints.maxHeight - padding.vertical,
                    ),
                  ),
                  child: Center(
                    child: RegistrationWall(
                      title: widget.title,
                      description: widget.description,
                      benefits: widget.benefits,
                      registerLabel: l10n.registrationWallRegister,
                      onRegister: () => context.read<GuestWallBloc>().add(
                        GuestWallEvent.signInRequested(
                          destination: widget.destination,
                          mode: SignInMode.register,
                        ),
                      ),
                      signInLabel: l10n.registrationWallSignIn,
                      onSignIn: () => context.read<GuestWallBloc>().add(
                        GuestWallEvent.signInRequested(
                          destination: widget.destination,
                          mode: SignInMode.signIn,
                        ),
                      ),
                      documentsLabel: l10n.registrationWallDocuments,
                      onDocuments: () => unawaited(
                        context.router.pushPath(
                          ClientPreferencesPaths.legalDocuments,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
