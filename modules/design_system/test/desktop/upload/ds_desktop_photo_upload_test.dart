import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

DsDesktopPhotoUpload _upload(
  DsPhotoUploadStatus status, {
  List<String>? calls,
  bool dragOver = false,
  bool enabled = true,
}) => DsDesktopPhotoUpload(
  label: 'Фотография',
  hint: 'Добавьте фотографию',
  chooseLabel: 'Выбрать фото',
  requirements: 'JPG, PNG · до 10 МБ',
  status: status,
  filename: 'photo.jpg',
  statusText: 'Статус',
  progress: status == DsPhotoUploadStatus.uploading ? 0.5 : null,
  uploadLabel: status == DsPhotoUploadStatus.error ? 'Повторить' : 'Загрузить',
  removeLabel: 'Удалить фото',
  cancelLabel: 'Отмена',
  onChoose: () => calls?.add('choose'),
  onUpload: () => calls?.add('upload'),
  onRemove: () => calls?.add('remove'),
  onCancel: () => calls?.add('cancel'),
  dragOver: dragOver,
  enabled: enabled,
);

/// Whether the preview carries the 2 dp `Primary` drag-over outline.
bool _outlined(WidgetTester tester, Color primary) => tester
    .widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(DsDesktopPhotoUpload),
        matching: find.byType(DecoratedBox),
      ),
    )
    .any(
      (box) =>
          box.decoration is ShapeDecoration &&
          ((box.decoration as ShapeDecoration).shape as OutlinedBorder)
                  .side
                  .color ==
              primary &&
          ((box.decoration as ShapeDecoration).shape as OutlinedBorder)
                  .side
                  .width ==
              2,
    );

void main() {
  usePackageAssets();
  final primary = DsTheme.light().colorScheme.primary;

  testWidgets('statuses show the Figma buttons and call back', (tester) async {
    const buttons = {
      DsPhotoUploadStatus.empty: ['Выбрать фото'],
      DsPhotoUploadStatus.selected: ['Загрузить', 'Удалить фото'],
      DsPhotoUploadStatus.uploading: ['Отмена'],
      DsPhotoUploadStatus.uploaded: ['Удалить фото'],
      DsPhotoUploadStatus.error: ['Повторить', 'Удалить фото'],
    };
    for (final MapEntry(key: status, value: labels) in buttons.entries) {
      final calls = <String>[];
      await pumpDesktop(
        tester,
        SingleChildScrollView(child: _upload(status, calls: calls)),
      );
      final shown = tester
          .widgetList<DsButton>(find.byType(DsButton))
          .map((b) => b.label)
          .toList();
      expect(shown, labels, reason: '$status');
      for (final label in labels) {
        await tester.tap(find.text(label));
      }
      expect(calls, hasLength(labels.length), reason: '$status');
    }
  });

  testWidgets('fills its parent; 560 inside an unbounded row', (tester) async {
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _upload(DsPhotoUploadStatus.empty),
      ),
    );
    expect(
      tester.getSize(find.byType(DsDesktopPhotoUpload)).width,
      DsSize.desktopPhotoUploadDefaultWidth,
    );
    await pumpDesktop(
      tester,
      SizedBox(width: 300, child: _upload(DsPhotoUploadStatus.empty)),
    );
    expect(tester.getSize(find.byType(DsDesktopPhotoUpload)).width, 300);
  });

  testWidgets('drag over outlines the preview; not while disabled', (
    tester,
  ) async {
    await pumpDesktop(tester, _upload(DsPhotoUploadStatus.empty));
    expect(_outlined(tester, primary), isFalse);
    await pumpDesktop(
      tester,
      _upload(DsPhotoUploadStatus.empty, dragOver: true),
    );
    expect(_outlined(tester, primary), isTrue);
    await pumpDesktop(
      tester,
      _upload(DsPhotoUploadStatus.empty, dragOver: true, enabled: false),
    );
    expect(_outlined(tester, primary), isFalse);
  });

  testWidgets('disabled ignores taps', (tester) async {
    final calls = <String>[];
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        child: _upload(
          DsPhotoUploadStatus.selected,
          calls: calls,
          enabled: false,
        ),
      ),
    );
    await tester.tap(find.text('Загрузить'), warnIfMissed: false);
    expect(calls, isEmpty);
    expect(
      tester
          .widgetList<DsButton>(find.byType(DsButton))
          .every((b) => b.onPressed == null),
      isTrue,
    );
  });

  testWidgets('progress asserts its range', (tester) async {
    expect(
      () => DsDesktopPhotoUpload(
        label: 'a',
        hint: 'b',
        chooseLabel: 'c',
        requirements: 'd',
        progress: -1,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('320 wide, text scale 2, every status: no overflow', (
    tester,
  ) async {
    for (final status in DsPhotoUploadStatus.values) {
      await pumpDesktop(
        tester,
        SingleChildScrollView(
          child: SizedBox(width: 320, child: _upload(status)),
        ),
        size: const Size(320, 800),
        textScale: 2,
      );
      expect(tester.takeException(), isNull, reason: '$status');
    }
  });

  testWidgets('same layout as the mobile PhotoUpload at the same width', (
    tester,
  ) async {
    for (final status in DsPhotoUploadStatus.values) {
      final desktop = _upload(status);
      await pumpDesktop(
        tester,
        SingleChildScrollView(child: SizedBox(width: 408, child: desktop)),
      );
      final desktopSize = tester.getSize(find.byType(DsDesktopPhotoUpload));
      final desktopTexts = [
        for (final text in find.byType(Text).evaluate())
          tester.getTopLeft(find.byWidget(text.widget)),
      ];
      await pumpDesktop(
        tester,
        SingleChildScrollView(
          child: SizedBox(
            width: 408,
            child: DsPhotoUpload(
              label: desktop.label,
              hint: desktop.hint,
              chooseLabel: desktop.chooseLabel,
              requirements: desktop.requirements,
              status: status,
              filename: desktop.filename,
              statusText: desktop.statusText,
              progress: desktop.progress,
              uploadLabel: desktop.uploadLabel,
              removeLabel: desktop.removeLabel,
              cancelLabel: desktop.cancelLabel,
              onChoose: desktop.onChoose,
              onUpload: desktop.onUpload,
              onRemove: desktop.onRemove,
              onCancel: desktop.onCancel,
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(DsPhotoUpload)),
        desktopSize,
        reason: '$status',
      );
      expect(
        [
          for (final text in find.byType(Text).evaluate())
            tester.getTopLeft(find.byWidget(text.widget)),
        ],
        desktopTexts,
        reason: '$status',
      );
    }
    // Unbounded: mobile 408, desktop 560.
    await pumpDesktop(
      tester,
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DsPhotoUpload(
          label: 'a',
          hint: 'b',
          chooseLabel: 'c',
          requirements: 'd',
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(DsPhotoUpload)).width,
      DsSize.scaffoldDefaultWidth,
    );
  });
}
