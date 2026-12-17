import 'dart:async';

import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What sits above the navigator, in the builder of the app. Outermost
/// first: the developer tools, the mandatory update, the maintenance state,
/// the push host, the scans queued offline, the reports queued offline, then
/// the navigator.
///
/// - The update overlay is above the maintenance one: a mandatory update
///   wins, and nothing the navigator shows escapes the blocking state
///   (Story 101.8, D4; Story 101.9).
/// - A change of the user or of a state rebuilds the overlays, never the
///   navigator: [child] is the same widget, so it stays mounted.
/// - It starts the optional guest onboarding after the first frame (Story
///   103.1, BRQ-01 S1).
class AppOverlays extends StatefulWidget {
  const AppOverlays({
    required this.router,
    required this.incomingLinks,
    required this.child,
    super.key,
  });

  final ClientAppRouter router;
  final IncomingLinks incomingLinks;

  /// The navigator.
  final Widget child;

  @override
  State<AppOverlays> createState() => _AppOverlaysState();
}

class _AppOverlaysState extends State<AppOverlays> {
  late final UserBloc _userBloc = context.read<UserBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_launchOnboarding()),
    );
  }

  Future<void> _launchOnboarding() async {
    if (!mounted) return;
    await OnboardingLauncher(
      isGuest: () async => await settledUser(_userBloc) == null,
      open: () {
        if (mounted) unawaited(widget.router.push(const OnboardingRoute()));
      },
    ).run();
  }

  @override
  Widget build(BuildContext context) => DebugOverlay(
    navigatorKey: widget.router.navigatorKey,
    bannerColor: context.dsColors.primary,
    environment: Env.flavor,
    child: MandatoryUpdateOverlay(
      child: MaintenanceOverlay(
        child: BlocBuilder<UserBloc, UserState>(
          buildWhen: (previous, next) => previous.user?.id != next.user?.id,
          builder: (context, userState) => PushHost(
            signedIn: userState.user != null,
            onOpen: widget.incomingLinks.open,
            child: PendingScanSync(
              userId: userState.user?.id,
              child: PendingReportsSync(
                signedIn: userState.user != null,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
