import 'package:client_auth/src/features/sign_in_with_browser/presentation/widgets/auth_hero_animation.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpHero(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      home: const Scaffold(body: AuthHeroAnimation()),
    ),
  );

  bool animates(WidgetTester tester) =>
      tester.widget<LottieBuilder>(find.byType(LottieBuilder)).animate ?? true;

  testWidgets('plays the animation by default', (tester) async {
    await pumpHero(tester);

    expect(animates(tester), isTrue);
  });

  testWidgets('stands still when the system reduces motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpHero(tester);

    expect(animates(tester), isFalse);
  });
}
