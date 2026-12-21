import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/guest_access/presentation/blocs/guest_wall/guest_wall_bloc.dart';
import 'package:shared/ui_mobile.dart';

import '../../../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../../../design_system/test/support/package_assets.dart';

class MockStackRouter extends Mock implements StackRouter {}

class MockSavePendingIntent extends Mock implements SavePendingIntentUseCase {}

const _destination = PendingDestination.tab(ClientMainTab.home);
const _register = 'Register';
const _signIn = 'Already have an account? Sign in';
const _documents = 'Documents and rules';

/// The floating main navigation the shell draws over the page.
const _barHeight = 80.0;

void main() {
  usePackageAssets();

  late MockStackRouter router;
  late MockSavePendingIntent save;
  late MainTabReselection reselection;

  setUpAll(() => registerFallbackValue(_destination));

  setUp(() async {
    await GetIt.instance.reset();
    router = MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
    save = MockSavePendingIntent();
    when(() => save(any())).thenAnswer((_) async => const Right(unit));
    GetIt.instance.registerFactory<GuestWallBloc>(() => GuestWallBloc(save));
    reselection = MainTabReselection();
  });

  tearDown(() async {
    reselection.dispose();
    await GetIt.instance.reset();
  });

  Future<void> pumpWall(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    bool underBar = false,
    String? backBarTitle,
    List<String> benefits = const ['One', 'Two', 'Three'],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MainTabReselectionScope(
        reselection: reselection,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: DsTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            ...GlobalMaterialLocalizations.delegates,
            DesignSystemLocalizations.delegate,
            SharedLocalizations.delegate,
          ],
          supportedLocales: SharedLocalizations.supportedLocales,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(textScale),
                // The shell's `extendBody` hands the bar to its pages as
                // bottom padding.
                padding: underBar
                    ? media.padding.copyWith(bottom: _barHeight)
                    : media.padding,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: StackRouterScope(
            controller: router,
            stateHash: 0,
            child: GuestWall(
              title: 'Title',
              description: 'Description',
              benefits: [
                for (final benefit in benefits)
                  (icon: DsIcons.person, label: benefit),
              ],
              destination: _destination,
              backBarTitle: backBarTitle,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  double offset(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

  testWidgets('Register saves the destination and opens the registration', (
    tester,
  ) async {
    await pumpWall(tester);

    await tester.tap(find.text(_register));
    await tester.pump();

    verifyInOrder([
      () => save(_destination),
      () => router.pushPath<Object?>(
        ClientAuthPaths.signInWith(mode: SignInMode.register.name),
      ),
    ]);
  });

  testWidgets('Sign in saves the destination and opens the sign-in', (
    tester,
  ) async {
    await pumpWall(tester);

    await tester.tap(find.text(_signIn));
    await tester.pump();

    verifyInOrder([
      () => save(_destination),
      () => router.pushPath<Object?>(
        ClientAuthPaths.signInWith(mode: SignInMode.signIn.name),
      ),
    ]);
  });

  testWidgets('Documents opens the legal documents without sign-in', (
    tester,
  ) async {
    await pumpWall(tester, size: const Size(390, 1000));

    await tester.tap(find.text(_documents));
    await tester.pump();

    verify(
      () => router.pushPath<Object?>(ClientPreferencesPaths.legalDocuments),
    ).called(1);
    verifyNever(() => save(any()));
  });

  testWidgets('shows the copy and no app bar by default', (tester) async {
    await pumpWall(tester);

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('a full page shows a design system app bar with Back', (
    tester,
  ) async {
    await pumpWall(tester, backBarTitle: 'Orders');

    expect(find.widgetWithText(DsAppBar, 'Orders'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DsAppBar),
        matching: find.byType(DsIconButton),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a main tab shows no app bar', (tester) async {
    await pumpWall(tester);

    expect(find.byType(DsAppBar), findsNothing);
  });

  for (final size in const [
    Size(360, 800),
    Size(800, 360),
    Size(768, 1024),
    Size(1024, 768),
    Size(1366, 1024),
  ]) {
    testWidgets('lays out at ${size.width.toInt()} × ${size.height.toInt()}', (
      tester,
    ) async {
      await pumpWall(tester, size: size, backBarTitle: 'Orders');

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the content scrolls behind the floating bar and ends above it', (
    tester,
  ) async {
    const screen = Size(390, 500);
    await pumpWall(tester, size: screen, underBar: true);

    final viewport = tester.getRect(find.byType(Scrollable));
    expect(viewport.bottom, screen.height, reason: 'runs under the bar');

    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();

    expect(
      tester.getRect(find.text(_documents)).bottom,
      lessThanOrEqualTo(screen.height - _barHeight),
      reason: 'the last link scrolls above the bar',
    );
  });

  testWidgets('tapping the active tab again scrolls to the top', (
    tester,
  ) async {
    await pumpWall(tester, size: const Size(390, 500));
    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position
          ..jumpTo(150);
    await tester.pump();
    expect(position.pixels, 150);

    reselection.reselect();
    await tester.pumpAndSettle();

    expect(offset(tester), 0);
  });

  testWidgets('does not overflow at 200 % text on 360 dp', (tester) async {
    await pumpWall(
      tester,
      size: const Size(360, 640),
      textScale: 2,
      underBar: true,
    );

    expect(tester.takeException(), isNull);
    final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(_signIn), findsOneWidget);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    await pumpWall(tester, backBarTitle: 'Orders');

    await expectAccessibilityGuidelines(tester);
  });
}
