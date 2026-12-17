import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/illustrations/auth_hero_illustration.dart';

/// `Product/Shared/AuthHero`: the welcome art of the sign-in screen
/// (BRQ-01 S3 / S4 entry), drawn by the design system's
/// `DsAuthHeroArt` in the colours of the current theme.
///
/// Fills the width it is given up to the Figma 392 and keeps the 392 × 340
/// ratio, centred; without a width bound it is 392 × 340. Decorative
/// (excluded from semantics). Static: the Figma motion is deferred
/// (decision A1).
class AuthHero extends StatelessWidget {
  const AuthHero({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: DsSize.authHero.width),
      // The art keeps the 392 : 340 ratio.
      child: const DsAuthHeroArt(AuthHeroIllustration()),
    ),
  );
}
