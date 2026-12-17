import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';

class MockStackRouter extends Mock implements StackRouter {}

class MockPendingIntentWriter extends Mock implements PendingIntentWriter {}

const _destination = PendingDestination.tab(ClientMainTab.myEvents);
const _register = 'Register';
const _signIn = 'Already have an account? Sign in';
const _documents = 'Documents and rules';

/// The floating main navigation the shell draws over the page.
const _barHeight = 80.0;

void main() {
  usePackageAssets();

  late MockStackRouter router;
  late MockPendingIntentWriter writer;
  late MainTabReselection reselection;

  setUpAll(() => registerFallbackValue(_destination));

  setUp(() {
    router = MockStackRouter();
    when(() => router.pushPath<Object?>(any())).thenAnswer((_) async => null);
    writer = MockPendingIntentWriter();
    when(() => writer.write(any())).thenAnswer((_) async {});
    reselection = MainTabReselection();
  });

  tearDown(() => reselection.dispose());

  Future<void> pumpWall(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    bool underBar = false,
    bool showBackBar = false,
    List<String> benefits = const ['One', 'Two', 'Three'],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepositoryProvider<PendingIntentWriter>.value(
        value: writer,
        child: MainTabReselectionScope(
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
                showBackBar: showBackBar,
              ),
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
      () => writer.write(_destination),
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
      () => writer.write(_destination),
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
    verifyNever(() => writer.write(any()));
  });

  testWidgets('shows the copy and no app bar by default', (tester) async {
    await pumpWall(tester);

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('a full page shows an app bar', (tester) async {
    await pumpWall(tester, showBackBar: true);

    expect(find.byType(AppBar), findsOneWidget);
  });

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
    final handle = tester.ensureSemantics();
    await pumpWall(tester, showBackBar: true);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
