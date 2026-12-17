import 'dart:async';

import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart';
import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart';
import 'package:client_profile/src/features/profile_editor/presentation/screens/profile_editor_screen.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../../design_system/test/support/accessibility_guidelines.dart';
import '../../../../../design_system/test/support/package_assets.dart';
import '../support/profile_editor_fixtures.dart';

class _MockLoad extends Mock implements LoadProfileEditorUseCase {}

class _MockSave extends Mock implements SaveProfileUseCase {}

void main() {
  usePackageAssets();

  late _MockLoad load;
  late _MockSave save;

  setUpAll(() => registerFallbackValue(savedProfile));

  setUp(() {
    load = _MockLoad();
    save = _MockSave();
    when(() => load(any())).thenAnswer((_) async => const Right(editorData));
  });

  Future<ProfileEditorBloc> pump(
    WidgetTester tester, {
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = ProfileEditorBloc(load, save)
      ..add(ProfileEditorEvent.started(languageCode: locale));
    // Closing inside the fake-async test zone is not awaited: it would hang.
    addTearDown(() => unawaited(bloc.close()));
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        theme: DsTheme.light(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          ClientProfileLocalizations.delegate,
          DesignSystemLocalizations.delegate,
          SharedLocalizations.delegate,
        ],
        supportedLocales: ClientProfileLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: bloc,
                      child: const ProfileEditorScreen(),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return bloc;
  }

  Finder field(String label) => find.widgetWithText(DsTextField, label);

  testWidgets('shows the saved values, no avatar or cover control', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Aida Nur'), findsOneWidget);
    expect(find.text('Hiking'), findsOneWidget);
    // An interest that is not chosen is only in the picker behind Add.
    expect(find.text('Board games'), findsNothing);
    expect(find.text('Add'), findsNWidgets(2));
    expect(find.text('Russian'), findsOneWidget);
    expect(find.textContaining('Avatar'), findsNothing);
    expect(find.textContaining('Cover'), findsNothing);
    // Nothing changed yet: Done (save) in the app bar is off.
    expect(
      tester.widget<DsButton>(find.widgetWithText(DsButton, 'Done')).onPressed,
      isNull,
    );
  });

  testWidgets('an invalid name shows an inline error and saves nothing', (
    tester,
  ) async {
    when(() => save(any())).thenAnswer(
      (_) async => const Left(
        DisplayNameTooShortFailure(minLength: 2, source: 't'),
      ),
    );
    await pump(tester);

    await tester.enterText(field('Name'), 'A');
    await tester.pump();
    await tester.tap(find.widgetWithText(DsButton, 'Done'));
    await tester.pumpAndSettle();

    expect(find.text('The name must be at least 2 characters'), findsOneWidget);
  });

  testWidgets('leaving with unsaved changes asks; keep editing stays', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('Name'), 'Aida');
    await tester.pump();

    Navigator.of(tester.element(field('Name'))).maybePop();
    await tester.pumpAndSettle();

    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(field('Name'), findsOneWidget);
  });

  testWidgets('leaving without changes does not ask', (tester) async {
    await pump(tester);

    Navigator.of(tester.element(field('Name'))).maybePop();
    await tester.pumpAndSettle();

    expect(find.text('Leave without saving?'), findsNothing);
    expect(field('Name'), findsNothing);
  });

  testWidgets('a load failure offers Retry', (tester) async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    final bloc = await pump(tester);

    expect(find.text('No connection'), findsOneWidget);
    when(() => load(any())).thenAnswer((_) async => const Right(editorData));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(bloc.state.draft, savedProfile);
    expect(field('Name'), findsOneWidget);
  });

  testWidgets('Retry keeps the error on screen with its button loading', (
    tester,
  ) async {
    when(() => load(any())).thenAnswer(
      (_) async => const Left(NoConnectionFailure(source: 't')),
    );
    await pump(tester);

    final pending = Completer<Either<Failure, ProfileEditorData>>();
    when(() => load(any())).thenAnswer((_) => pending.future);
    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(find.text('No connection'), findsOneWidget);
    final page = tester.widget<DsAnswerPage>(find.byType(DsAnswerPage));
    expect(page.primaryActionLoading, isTrue);

    pending.complete(const Right(editorData));
    await tester.pumpAndSettle();
    expect(field('Name'), findsOneWidget);
  });

  group('accessibility (NFR-06)', () {
    testWidgets('meets the tap-target, label and contrast guidelines', (
      tester,
    ) async {
      await pump(tester);

      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('reflows without clipping at 200 % text on a phone width', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pump(tester);
      tester.view.physicalSize = Size(360, tester.view.physicalSize.height);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}
