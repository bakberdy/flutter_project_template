import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/desktop_harness.dart';
import '../../support/package_assets.dart';

const _title = 'Добавьте файл';
const _prompt = 'Выберите файл или перетащите его сюда.';
const _hint = 'PDF, PNG, JPG · до 10 МБ';
const _choose = 'Выбрать файл';
const _details = 'document.pdf · 2.4 МБ';

DsFileUpload _upload({
  DsFileUploadStatus status = DsFileUploadStatus.idle,
  List<String>? calls,
  bool dragOver = false,
  bool enabled = true,
  double? progress,
  String? removeLabel,
}) => DsFileUpload(
  title: _title,
  description: _prompt,
  hint: _hint,
  chooseLabel: _choose,
  status: status,
  uploadedTitle: 'Файл загружен',
  fileDetails: _details,
  progress: progress,
  progressLabel: 'Загрузка · 60%',
  errorText: 'Файл слишком большой. Максимум 10 МБ.',
  replaceLabel: 'Заменить файл',
  retryLabel: 'Повторить',
  removeLabel: removeLabel,
  onChoose: () => calls?.add('choose'),
  onRetry: () => calls?.add('retry'),
  onRemove: () => calls?.add('remove'),
  dragOver: dragOver,
  enabled: enabled,
);

Future<void> _pump(WidgetTester tester, Widget child, {double width = 358}) =>
    pumpDesktop(tester, SizedBox(width: width, child: child));

/// The foreground (state layer, focus ring) and background (fill, border)
/// decorations of the card.
(ShapeDecoration, ShapeDecoration) _decorations(WidgetTester tester) {
  final boxes = tester
      .widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(DsFileUpload),
          matching: find.byType(DecoratedBox),
        ),
      )
      .toList();
  return (
    boxes[0].decoration as ShapeDecoration,
    boxes[1].decoration as ShapeDecoration,
  );
}

BorderSide _border(WidgetTester tester) =>
    (_decorations(tester).$2.shape as RoundedRectangleBorder).side;

bool _hasIcon(DsIcons icon) => find
    .byWidgetPredicate((w) => w is DsIcon && w.icon == icon)
    .evaluate()
    .isNotEmpty;

void main() {
  usePackageAssets();
  final scheme = DsTheme.light().colorScheme;

  testWidgets('idle: icon, texts, choose button; padding 24, outline', (
    tester,
  ) async {
    await _pump(tester, _upload());
    expect(_hasIcon(DsIcons.image), isTrue);
    for (final text in [_title, _prompt, _hint, _choose]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.text(_details), findsNothing);
    final box = tester.getRect(find.byType(DsFileUpload));
    expect(box.width, 358);
    expect(
      tester.getTopLeft(find.byType(DsIcon)) - box.topLeft,
      const Offset(24, 24),
    );
    final border = _border(tester);
    expect(border.color, scheme.outlineVariant);
    expect(border.width, 1);
    expect(_decorations(tester).$2.color, scheme.surface);
    expect(
      tester.widget<DsButton>(find.byType(DsButton)).type,
      DsButtonType.outlined,
    );
  });

  testWidgets('unbounded width falls back to 358', (tester) async {
    await pumpDesktop(
      tester,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: _upload(),
      ),
    );
    expect(
      tester.getSize(find.byType(DsFileUpload)).width,
      DsSize.fileUploadDefaultWidth,
    );
  });

  testWidgets('idle card is one button: tap, inner button, Enter, Space', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(
      tester,
      Column(
        children: [
          _upload(calls: calls),
          DsButton(label: 'Next', onPressed: () {}),
        ],
      ),
    );
    await tester.tap(find.text(_title));
    await tester.tap(find.text(_choose));
    expect(calls, ['choose', 'choose']);

    await pressKey(tester, LogicalKeyboardKey.tab);
    final (foreground, _) = _decorations(tester);
    final ring = (foreground.shape as RoundedRectangleBorder).side;
    expect(ring.color, scheme.primary);
    expect(ring.width, 2);
    await pressKey(tester, LogicalKeyboardKey.enter);
    await pressKey(tester, LogicalKeyboardKey.space);
    expect(calls, hasLength(4));

    // One Tab stop: the next Tab leaves the card.
    await pressKey(tester, LogicalKeyboardKey.tab);
    expect(_decorations(tester).$1.shape, isA<RoundedRectangleBorder>());
    expect(
      (_decorations(tester).$1.shape as RoundedRectangleBorder).side,
      BorderSide.none,
    );
  });

  testWidgets('idle semantics: one button with the texts', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _upload());
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^$_title'))),
      isSemantics(
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
        label: '$_title\n$_prompt\n$_hint',
      ),
    );
    handle.dispose();
  });

  testWidgets('hover and press lay On Surface 8 % / 10 %', (tester) async {
    await _pump(tester, _upload());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text(_hint)));
    await tester.pump();
    expect(_decorations(tester).$1.color?.a, closeTo(DsState.hover, 0.01));
    final press = await tester.startGesture(tester.getCenter(find.text(_hint)));
    await tester.pump();
    expect(
      _decorations(tester).$1.color?.a,
      closeTo(DsState.pressed, 0.01),
    );
    await press.up();
  });

  testWidgets('drag over: 2 dp Primary border; ignored when not idle', (
    tester,
  ) async {
    await _pump(tester, _upload(dragOver: true));
    expect(_border(tester).color, scheme.primary);
    expect(_border(tester).width, 2);
    await _pump(
      tester,
      _upload(status: DsFileUploadStatus.uploaded, dragOver: true),
    );
    expect(_border(tester).color, scheme.outlineVariant);
  });

  testWidgets('uploading: progress, live label, no button, not a button', (
    tester,
  ) async {
    await _pump(
      tester,
      _upload(status: DsFileUploadStatus.uploading, progress: 0.6),
    );
    expect(tester.widget<DsProgress>(find.byType(DsProgress)).value, 0.6);
    expect(tester.getSize(find.byType(DsProgress)).height, 4);
    expect(find.byType(DsButton), findsNothing);
    expect(find.text(_details), findsOneWidget);
    // The label changes every tick: not a live region.
    expect(
      find.ancestor(
        of: find.text('Загрузка · 60%'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.liveRegion ?? false),
        ),
      ),
      findsNothing,
    );
    await _pump(tester, _upload(status: DsFileUploadStatus.uploading));
    expect(
      tester.widget<DsProgress>(find.byType(DsProgress)).value,
      isNull,
    );
    expect(
      () => DsFileUpload(
        title: 'a',
        description: 'b',
        hint: 'c',
        chooseLabel: 'd',
        progress: 2,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('uploaded: check icon, uploaded title, replace chooses', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(
      tester,
      _upload(
        status: DsFileUploadStatus.uploaded,
        calls: calls,
        removeLabel: 'Удалить',
      ),
    );
    expect(_hasIcon(DsIcons.check), isTrue);
    expect(find.text('Файл загружен'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Файл загружен'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.liveRegion ?? false),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(_title), findsNothing);
    expect(find.text(_details), findsOneWidget);
    await tester.tap(find.text('Заменить файл'));
    await tester.tap(find.text('Удалить'));
    expect(calls, ['choose', 'remove']);
    // The card itself is not a button.
    await tester.tap(find.text(_hint));
    expect(calls, hasLength(2));
  });

  testWidgets('error: Error border and icon, live message, retry', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(
      tester,
      _upload(status: DsFileUploadStatus.error, calls: calls),
    );
    expect(_border(tester).color, scheme.error);
    expect(_hasIcon(DsIcons.error), isTrue);
    final message = find.text('Файл слишком большой. Максимум 10 МБ.');
    expect(tester.widget<Text>(message).style?.color, scheme.error);
    expect(
      find.ancestor(
        of: message,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.liveRegion ?? false),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Удалить'), findsNothing);
    await tester.tap(find.text('Повторить'));
    expect(calls, ['retry']);
  });

  testWidgets('disabled: dimmed, buttons disabled, taps and keys ignored', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(tester, _upload(calls: calls, enabled: false));
    expect(
      tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.text(_title),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      DsState.disabledContent,
    );
    expect(
      tester.widget<DsButton>(find.byType(DsButton)).onPressed,
      isNull,
    );
    await tester.tap(find.text(_title), warnIfMissed: false);
    await pressKey(tester, LogicalKeyboardKey.tab);
    await pressKey(tester, LogicalKeyboardKey.enter);
    expect(calls, isEmpty);
  });

  testWidgets('320 wide, text scale 2, every status: no overflow', (
    tester,
  ) async {
    for (final status in DsFileUploadStatus.values) {
      await pumpDesktop(
        tester,
        SingleChildScrollView(
          child: SizedBox(
            width: 320,
            child: _upload(status: status, removeLabel: 'Удалить'),
          ),
        ),
        size: const Size(320, 800),
        textScale: 2,
      );
      expect(tester.takeException(), isNull, reason: '$status');
    }
  });
}
