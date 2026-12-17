import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/features/public_profile/presentation/blocs/public_profile/public_profile_bloc.dart';
import 'package:client_profile/src/features/public_profile/presentation/widgets/public_profile_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Another person's public profile (BRQ-02 S1, S2, A1, A2, A13, AC1, AC2,
/// AC19), opened by path (`ClientProfilePaths.publicProfile`) for a signed-in
/// viewer. A guest never reaches it: the client app shows the registration wall
/// and sends no request (BRQ-01 S11, AC20).
@RoutePage()
class PublicProfileScreen extends StatelessWidget implements AutoRouteWrapper {
  const PublicProfileScreen({@PathParam() required this.userId, super.key});

  final String userId;

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<PublicProfileBloc>(param1: userId)
          ..add(const PublicProfileEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PublicProfileView(onBack: () => unawaited(context.router.maybePop())),
  );
}
