import 'package:client_auth/gen/assets.gen.dart';
import 'package:design_system/design_system.dart' hide Assets;
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

/// The welcome art of the phone sign-in screen (BRQ-01 S3), the looping
/// motion version of `AuthHero`: the badges float, the dotted routes
/// run to the meeting point, the point pulses and the sparkles twinkle.
///
/// Painted in the colours of the current theme: the animation names every
/// fill and stroke after its colour role (`brand`, `tertiaryContainer`,
/// `onSurface`, `surface`, `onPrimary`) and each role is replaced here.
/// Fills the width it is given up to the Figma 392 and keeps the 392 × 340
/// ratio, centred. Decorative (excluded from semantics); it stands still
/// when the system asks to reduce motion.
class AuthHeroAnimation extends StatelessWidget {
  const AuthHeroAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final roles = <String, Color>{
      'brand': context.dsBrand.brand,
      'tertiaryContainer': scheme.tertiaryContainer,
      'onSurface': scheme.onSurface,
      'surface': scheme.surface,
      'onPrimary': scheme.onPrimary,
    };
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: DsSize.authHero.width),
        child: ExcludeSemantics(
          child: AspectRatio(
            aspectRatio: DsSize.authHero.aspectRatio,
            child: Lottie.asset(
              Assets.clientAuth.animations.authHero,
              animate: !MediaQuery.disableAnimationsOf(context),
              width: double.infinity,
              height: double.infinity,
              delegates: LottieDelegates(
                values: [
                  for (final MapEntry(:key, :value) in roles.entries) ...[
                    ValueDelegate.color(['**', key], value: value),
                    ValueDelegate.strokeColor(['**', key], value: value),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
