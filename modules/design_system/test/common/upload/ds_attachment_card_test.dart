import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/accessibility_guidelines.dart';
import '../../support/package_assets.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

DsAttachmentCard _card({
  DsAttachmentType type = DsAttachmentType.file,
  DsAttachmentStatus status = DsAttachmentStatus.ready,
  double? progress,
  Widget? cover,
  bool showRemove = true,
  List<String>? calls,
  bool withCallbacks = true,
}) => DsAttachmentCard(
  name: 'Маршрут_Кок-Жайлау.pdf',
  details: '1,8 МБ',
  removeLabel: 'Удалить вложение',
  type: type,
  status: status,
  cover: cover,
  progress: progress,
  progressLabel: '50%',
  errorMessage: 'Не удалось загрузить вложение',
  retryLabel: 'Повторить',
  showRemove: showRemove,
  onRemove: withCallbacks ? () => calls?.add('remove') : null,
  onRetry: withCallbacks ? () => calls?.add('retry') : null,
);

void main() {
  usePackageAssets();

  group('DsAttachmentCard', () {
    testWidgets('ready: name, details and remove only', (tester) async {
      final calls = <String>[];
      await _pump(tester, _card(calls: calls));
      expect(find.text('Маршрут_Кок-Жайлау.pdf'), findsOneWidget);
      expect(find.text('1,8 МБ'), findsOneWidget);
      expect(find.byType(DsProgress), findsNothing);
      expect(find.text('Не удалось загрузить вложение'), findsNothing);
      expect(find.byType(DsButton), findsNothing);
      final remove = tester.widget<DsIconButton>(
        find.byType(DsIconButton),
      );
      expect(remove.icon, DsIcons.close);
      expect(remove.type, DsButtonType.text);
      expect(remove.semanticLabel, 'Удалить вложение');
      await tester.tap(find.byType(DsIconButton));
      expect(calls, ['remove']);
      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('uploading: determinate progress with its percent', (
      tester,
    ) async {
      await _pump(
        tester,
        _card(status: DsAttachmentStatus.uploading, progress: 0.5),
      );
      final progress = tester.widget<DsProgress>(find.byType(DsProgress));
      expect(progress.value, 0.5);
      expect(progress.valueLabel, '50%');
      expect(find.byType(DsButton), findsNothing);
      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('uploading without progress is indeterminate', (tester) async {
      await _pump(tester, _card(status: DsAttachmentStatus.uploading));
      expect(
        tester.widget<DsProgress>(find.byType(DsProgress)).value,
        isNull,
      );
    });

    testWidgets('error: message and a working Retry', (tester) async {
      final calls = <String>[];
      await _pump(
        tester,
        _card(status: DsAttachmentStatus.error, calls: calls),
      );
      expect(find.text('Не удалось загрузить вложение'), findsOneWidget);
      expect(find.byType(DsProgress), findsNothing);
      final retry = tester.widget<DsButton>(find.byType(DsButton));
      expect(retry.label, 'Повторить');
      expect(retry.type, DsButtonType.text);
      await tester.tap(find.text('Повторить'));
      expect(calls, ['retry']);
      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('an error without a retryLabel offers no Retry', (
      tester,
    ) async {
      await _pump(
        tester,
        const DsAttachmentCard(
          name: 'Фото 1',
          removeLabel: 'Удалить вложение',
          status: DsAttachmentStatus.error,
          errorMessage: 'Файл больше 10 МБ',
        ),
      );
      expect(find.text('Файл больше 10 МБ'), findsOneWidget);
      expect(find.byType(DsButton), findsNothing);
    });

    testWidgets('null callbacks disable remove and Retry', (tester) async {
      await _pump(
        tester,
        _card(status: DsAttachmentStatus.error, withCallbacks: false),
      );
      expect(
        tester.widget<DsIconButton>(find.byType(DsIconButton)).onPressed,
        isNull,
      );
      expect(
        tester.widget<DsButton>(find.byType(DsButton)).onPressed,
        isNull,
      );
    });

    testWidgets('showRemove false hides the remove button', (tester) async {
      await _pump(tester, _card(showRemove: false));
      expect(find.byType(DsIconButton), findsNothing);
    });

    testWidgets('image: the cover shows above the row, a file ignores it', (
      tester,
    ) async {
      const cover = ColoredBox(key: Key('cover'), color: Colors.grey);
      await _pump(tester, _card(type: DsAttachmentType.image, cover: cover));
      expect(find.byKey(const Key('cover')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('cover'))).height,
        DsSize.attachmentCardCover,
      );
      await _pump(tester, _card(cover: cover));
      expect(find.byKey(const Key('cover')), findsNothing);
    });

    for (final status in DsAttachmentStatus.values) {
      testWidgets('${status.name} fits 360 dp at 200 % text', (tester) async {
        await _pump(
          tester,
          _card(status: status, progress: 0.5),
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
