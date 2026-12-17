import 'dart:async';
import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/navigation/paths/client_preferences_paths.dart';
import 'package:shared/src/common/navigation/pending_intent.dart';
import 'package:shared/src/common/navigation/sign_in_entry_x.dart';
import 'package:shared/src/features/shell/domain/contracts/main_tab_reselection.dart';
import 'package:shared/src/features/shell/presentation/widgets/common/registration_wall.dart';

/// The "Register first" page a guest sees on a protected main tab or on a
/// protected full page (BRQ-01 R17, R18, S11, AC21): [RegistrationWall]
/// with the caller's copy, no data of the protected place.
///
/// «Зарегистрироваться» and «Уже есть аккаунт? Войти» both open the sign-in
/// flow over the current screen (AC22) through `context.startSignIn`, and
/// [destination] is written as the pending intent so the same place opens
/// after signing in (BRQ-01 S2, R4). «Документы и правила» opens the legal
/// documents without signing in (BRQ-14 S2.4, AC5).
///
/// The content is centred and scrolls. It runs under the floating main
/// navigation (the shell sets `Scaffold.extendBody`), so it scrolls behind
/// the bar instead of being cut at its edge; the padding keeps it clear of
/// the status bar and lets its end scroll above the bar. Tapping the active
/// tab again scrolls it to the top ([MainTabScrollToTop] does nothing
/// outside a shell). A full page passes [showBackBar] to get an app bar
/// with Back.
class GuestWall extends StatefulWidget {
  const GuestWall({
    required this.title,
    required this.description,
    required this.benefits,
    required this.destination,
    this.showBackBar = false,
    super.key,
  });

  final String title;
  final String description;

  /// What an account unlocks; shown as static rows.
  final List<WallBenefit> benefits;

  /// Resumed after signing in or registering.
  final PendingDestination destination;

  /// Shows an app bar with Back above the wall.
  final bool showBackBar;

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
    return Scaffold(
      appBar: widget.showBackBar ? AppBar() : null,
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
                  onRegister: () => context.startSignIn(
                    intent: widget.destination,
                    mode: SignInMode.register,
                  ),
                  signInLabel: l10n.registrationWallSignIn,
                  onSignIn: () =>
                      context.startSignIn(intent: widget.destination),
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
    );
  }
}
