import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/feedback/feedback_folder.dart';
import 'package:design_system_widgetbook/src/base/common/feedback/snackbar_stage.dart';
import 'package:design_system_widgetbook/src/base/common/feedback/status_use_cases.dart';
import 'package:design_system_widgetbook/src/catalogue_tree.dart';
import 'package:design_system_widgetbook/src/design_system_widgetbook.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../../../../../modules/design_system/test/support/package_assets.dart';

void main() {
  usePackageAssets();

  Future<void> pumpCatalogue(WidgetTester tester, String initialRoute) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DesignSystemWidgetbook(initialRoute: '$initialRoute&preview'),
    );
    // The snackbar stage shows its snackbar after the first frames; its
    // entrance takes a few more.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  const families = {
    'Progress': DsProgress,
    'Skeleton': DsSkeleton,
    'Banner': DsBanner,
    'StateView': DsStateView,
    'AnswerPage': DsAnswerPage,
    'Illustration': DsIllustration,
    'Snackbar': SnackbarStage,
  };

  List<WidgetbookComponent> components() => [
    ...?FeedbackFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every feedback family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(FeedbackFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Progress'], [
      'Linear Determinate',
      'Linear Indeterminate',
      'Circular Determinate',
      'Circular Indeterminate',
    ]);
    expect(useCases['Skeleton'], ['Text', 'Avatar', 'Card']);
    expect(useCases['Banner'], [
      'Info',
      'Warning',
      'Error',
      'Success',
      'Offline',
    ]);
    expect(useCases['StateView'], [
      'Empty',
      'Error',
      'Offline',
      'No Permission',
    ]);
    expect(useCases['AnswerPage'], [
      'Success',
      'Error',
      'Empty',
      'Offline',
      'Loading',
    ]);
    expect(useCases['Illustration'], [
      for (final (name, _) in StatusUseCases.scenes) name,
    ]);
    expect(useCases['Snackbar'], [
      'Neutral',
      'Info',
      'Success',
      'Warning',
      'Error',
    ]);
  });

  final variants = <String, void Function(WidgetTester, String)>{
    for (final MapEntry(key: name, value: (type, determinate))
        in FeedbackFolder.progressVariants.entries)
      'Progress/$name': (tester, reason) {
        final progress = first<DsProgress>(tester);
        expect(progress.type, type, reason: reason);
        expect(progress.value != null, determinate, reason: reason);
      },
    for (final MapEntry(key: name, value: type)
        in FeedbackFolder.skeletonVariants.entries)
      'Skeleton/$name': (tester, reason) =>
          expect(first<DsSkeleton>(tester).type, type, reason: reason),
    for (final MapEntry(key: name, value: tone)
        in FeedbackFolder.bannerVariants.entries)
      'Banner/$name': (tester, reason) =>
          expect(first<DsBanner>(tester).tone, tone, reason: reason),
    for (final MapEntry(key: name, value: type)
        in StatusUseCases.stateViewVariants.entries)
      'StateView/$name': (tester, reason) => expect(
        first<DsStateView>(tester).illustration,
        type,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: status)
        in StatusUseCases.answerPageVariants.entries)
      'AnswerPage/$name': (tester, reason) {
        final page = first<DsAnswerPage>(tester);
        expect(page.status, status, reason: reason);
        expect(
          page.illustration,
          StatusUseCases.answerPageIllustrations[status],
          reason: reason,
        );
        final loading = status == DsAnswerPageStatus.loading;
        expect(page.primaryActionLabel == null, loading, reason: reason);
        expect(page.secondaryActionLabel == null, loading, reason: reason);
      },
    for (final (name, scene) in StatusUseCases.scenes)
      'Illustration/$name': (tester, reason) => expect(
        first<DsIllustration>(tester).art,
        scene,
        reason: reason,
      ),
    for (final MapEntry(key: name) in FeedbackFolder.snackbarVariants.entries)
      'Snackbar/$name': (tester, reason) => expect(
        find.text(FeedbackFolder.snackbarMessage),
        findsOneWidget,
        reason: reason,
      ),
  };

  testWidgets('every use case renders its component in a stage', (
    tester,
  ) async {
    for (final component in components()) {
      for (final useCase in component.useCases) {
        final path = CatalogueTree.route(component.name, useCase.name);
        await pumpCatalogue(tester, '/?path=$path');

        expect(tester.takeException(), isNull, reason: path);
        expect(
          find.byType(families[component.name] ?? Never),
          findsWidgets,
          reason: path,
        );
        expect(
          tester.widget<ActionStage>(find.byType(ActionStage)).width,
          component.name == 'Snackbar'
              ? FeedbackFolder.snackbarWidths.first
              : DsSize.referenceWidthMobile,
          reason: path,
        );
        variants['${component.name}/${useCase.name}']?.call(tester, path);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('the stage shows again only when its inputs change', (
    tester,
  ) async {
    var shown = 0;
    Widget stage(Object inputs) => MaterialApp(
      theme: DsTheme.light(),
      localizationsDelegates: DesignSystemLocalizations.localizationsDelegates,
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      home: SnackbarStage(
        width: 390,
        showLabel: FeedbackFolder.showSnackbar,
        inputs: inputs,
        onShow: (_) => shown++,
      ),
    );
    await tester.pumpWidget(stage(1));
    await tester.pump();
    expect(shown, 1);
    await tester.pumpWidget(stage(1));
    await tester.pump();
    expect(shown, 1);
    await tester.pumpWidget(stage(2));
    await tester.pump();
    expect(shown, 2);
  });

  testWidgets('the snackbar stage shows the snackbar again on demand', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      '/?path=${CatalogueTree.route('Snackbar', 'Success')}',
    );
    expect(find.text(FeedbackFolder.snackbarMessage), findsOneWidget);
    expect(find.text(FeedbackFolder.snackbarAction), findsOneWidget);
    await tester.tap(find.text(FeedbackFolder.snackbarAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(FeedbackFolder.snackbarMessage), findsNothing);
    await tester.tap(find.text(FeedbackFolder.showSnackbar));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(FeedbackFolder.snackbarMessage), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
