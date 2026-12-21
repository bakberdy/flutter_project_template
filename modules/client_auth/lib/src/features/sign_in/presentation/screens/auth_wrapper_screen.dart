import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

/// The root of the sign-in flow (phone, then code), stacked over the
/// signed-out shell by the client app.
@RoutePage()
class AuthWrapperScreen extends StatelessWidget {
  const AuthWrapperScreen({super.key});

  @override
  Widget build(BuildContext context) => const AutoRouter();
}
