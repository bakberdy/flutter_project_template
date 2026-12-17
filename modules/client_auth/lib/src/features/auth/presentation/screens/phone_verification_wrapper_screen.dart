import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

/// The root of the phone verification (phone, code, link confirmation),
/// pushed over the whole app by the `PhoneVerificationGate` (BRQ-01 R6,
/// A12). It pops with true once verified, false when closed.
@RoutePage()
class PhoneVerificationWrapperScreen extends StatelessWidget {
  const PhoneVerificationWrapperScreen({super.key});

  @override
  Widget build(BuildContext context) => const AutoRouter();
}
