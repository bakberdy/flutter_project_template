import 'dart:convert';

import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/package_assets.dart';

/// Pumps [home] in a themed app of [width] × 800 with the given media.
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  double width = 440,
  double textScale = 1,
  double top = 0,
  double bottom = 0,
  double keyboard = 0,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? DsTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        DesignSystemLocalizations.delegate,
      ],
      supportedLocales: DesignSystemLocalizations.supportedLocales,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          padding: EdgeInsets.only(
            top: top,
            bottom: keyboard > 0 ? 0 : bottom,
          ),
          viewPadding: EdgeInsets.only(top: top, bottom: bottom),
          viewInsets: EdgeInsets.only(bottom: keyboard),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(
          textDirection: direction,
          child: app ?? const SizedBox.shrink(),
        ),
      ),
      home: home,
    ),
  );
}

ColorScheme _colors(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first).dsColors;

double _opacityOf(WidgetTester tester, Finder text) => tester
    .widget<Opacity>(
      find.ancestor(of: text, matching: find.byType(Opacity)).first,
    )
    .opacity;

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

/// Lets image codecs run outside the fake clock, then rebuilds.
Future<void> _settleImages(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(Durations.short4));
    await tester.pump();
  }
}

void main() {
  usePackageAssets();

  group('DsPhotoUpload', () {
    DsPhotoUpload upload(
      DsPhotoUploadStatus status, {
      List<String>? calls,
      bool enabled = true,
      double? progress,
    }) => DsPhotoUpload(
      label: 'Фотография',
      hint: 'Добавьте фотографию',
      chooseLabel: 'Выбрать',
      requirements: 'JPG, PNG · до 10 МБ',
      status: status,
      filename: 'photo.jpg',
      statusText: 'Статус',
      progress: progress,
      uploadLabel: 'Загрузить',
      removeLabel: 'Удалить',
      cancelLabel: 'Отменить',
      onChoose: () => calls?.add('choose'),
      onUpload: () => calls?.add('upload'),
      onRemove: () => calls?.add('remove'),
      onCancel: () => calls?.add('cancel'),
      enabled: enabled,
    );

    Future<void> pumpUpload(WidgetTester tester, Widget child) => _pump(
      tester,
      Scaffold(body: SingleChildScrollView(child: child)),
      width: 408,
    );

    const buttons = {
      DsPhotoUploadStatus.empty: ['Выбрать'],
      DsPhotoUploadStatus.selected: ['Загрузить', 'Удалить'],
      DsPhotoUploadStatus.uploading: ['Отменить'],
      DsPhotoUploadStatus.uploaded: ['Удалить'],
      DsPhotoUploadStatus.error: ['Загрузить', 'Удалить'],
    };

    for (final MapEntry(key: status, value: labels) in buttons.entries) {
      testWidgets('${status.name}: buttons, texts and callbacks', (
        tester,
      ) async {
        final calls = <String>[];
        await pumpUpload(tester, upload(status, calls: calls, progress: 0.5));
        expect(
          tester
              .widgetList<DsButton>(find.byType(DsButton))
              .map((b) => b.label),
          labels,
        );
        final empty = status == DsPhotoUploadStatus.empty;
        expect(
          find.text('Добавьте фотографию'),
          empty ? findsOneWidget : findsNothing,
        );
        expect(find.text('photo.jpg'), empty ? findsNothing : findsOneWidget);
        expect(find.text('Статус'), empty ? findsNothing : findsOneWidget);
        expect(find.text('JPG, PNG · до 10 МБ'), findsOneWidget);
        expect(
          find.byType(DsProgress),
          status == DsPhotoUploadStatus.uploading
              ? findsOneWidget
              : findsNothing,
        );
        if (!empty) {
          final color = tester.widget<Text>(find.text('Статус')).style?.color;
          final colors = _colors(tester);
          expect(
            color,
            status == DsPhotoUploadStatus.error
                ? colors.error
                : colors.onSurfaceVariant,
          );
          // No preview image: the Image icon.
          expect(
            find.byWidgetPredicate(
              (w) => w is DsIcon && w.icon == DsIcons.image,
            ),
            findsOneWidget,
          );
        }
        for (final label in labels) {
          await tester.tap(find.text(label));
        }
        expect(calls, [
          for (final label in labels)
            switch (label) {
              'Выбрать' => 'choose',
              'Загрузить' => 'upload',
              'Удалить' => 'remove',
              _ => 'cancel',
            },
        ]);
      });
    }

    testWidgets('uploading progress and live status', (tester) async {
      await pumpUpload(
        tester,
        upload(DsPhotoUploadStatus.uploading, progress: 0.3),
      );
      expect(
        tester.widget<DsProgress>(find.byType(DsProgress)).value,
        0.3,
      );
      expect(
        tester
            .widget<Semantics>(
              find
                  .ancestor(
                    of: find.text('Статус'),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .liveRegion,
        isTrue,
      );
    });

    testWidgets('disabled: content at 38 %, buttons disabled once', (
      tester,
    ) async {
      final calls = <String>[];
      await pumpUpload(
        tester,
        upload(DsPhotoUploadStatus.selected, calls: calls, enabled: false),
      );
      for (final text in ['Фотография', 'photo.jpg', 'Статус']) {
        expect(_opacityOf(tester, find.text(text)), DsState.disabledContent);
      }
      for (final button in tester.widgetList<DsButton>(
        find.byType(DsButton),
      )) {
        expect(button.onPressed, isNull);
      }
      // No dimming layer above the buttons: their own disabled style only.
      expect(
        find.ancestor(
          of: find.byType(DsButton).first,
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
      await tester.tap(find.text('Загрузить'), warnIfMissed: false);
      expect(calls, isEmpty);
    });

    testWidgets('progress is named by the field label, not the status', (
      tester,
    ) async {
      await pumpUpload(
        tester,
        upload(DsPhotoUploadStatus.uploading, progress: 0.3),
      );
      expect(
        tester.widget<DsProgress>(find.byType(DsProgress)).semanticLabel,
        'Фотография',
      );
      expect(
        () => DsPhotoUpload(
          label: 'a',
          hint: 'b',
          chooseLabel: 'c',
          requirements: 'd',
          progress: 1.5,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('preview image is named and covers the box', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpUpload(
        tester,
        DsPhotoUpload(
          label: 'Фотография',
          hint: 'Добавьте фотографию',
          chooseLabel: 'Выбрать',
          requirements: 'JPG',
          status: DsPhotoUploadStatus.uploaded,
          preview: MemoryImage(_pixel),
          filename: 'photo.jpg',
        ),
      );
      await _settleImages(tester);
      expect(find.byType(Image), findsOneWidget);
      expect(
        tester.getSize(find.byType(Image)).height,
        DsSize.photoUploadPreview,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is DsIcon && w.icon == DsIcons.image,
        ),
        findsNothing,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('photo.jpg').first),
        isSemantics(label: 'photo.jpg', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('a failing preview falls back to the Image icon', (
      tester,
    ) async {
      await pumpUpload(
        tester,
        DsPhotoUpload(
          label: 'Фотография',
          hint: 'Добавьте фотографию',
          chooseLabel: 'Выбрать',
          requirements: 'JPG',
          status: DsPhotoUploadStatus.error,
          preview: MemoryImage(Uint8List.fromList(const [0, 1, 2, 3])),
        ),
      );
      await _settleImages(tester);
      expect(
        find.byWidgetPredicate(
          (w) => w is DsIcon && w.icon == DsIcons.image,
        ),
        findsOneWidget,
      );
    });

    testWidgets('fills the width; 408 when unbounded; 320 text scale 2', (
      tester,
    ) async {
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: upload(DsPhotoUploadStatus.empty),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(DsPhotoUpload)).width,
        DsSize.scaffoldDefaultWidth,
      );
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: upload(DsPhotoUploadStatus.error),
          ),
        ),
        width: 320,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(DsPhotoUpload)).width, 320);
    });
  });
}
