import 'dart:convert';
import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../actions/support/action_harness.dart';

/// A valid 1 × 1 PNG.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

ColorScheme _scheme(WidgetTester tester) =>
    tester.element(find.byType(Material).first).dsColors;

/// Fill colours of the [ColoredBox]es under [of].
List<Color> _fills(WidgetTester tester, Finder of) => tester
    .widgetList<ColoredBox>(
      find.descendant(of: of, matching: find.byType(ColoredBox)),
    )
    .map((box) => box.color)
    .toList();

void main() {
  group('DsAvatar', () {
    test('initials come from the first graphemes of the name', () {
      expect(DsAvatar.initialsOf('Бакберди Есентай'), 'БЕ');
      expect(DsAvatar.initialsOf('  айгерим  '), 'АЙ');
      expect(DsAvatar.initialsOf('Ан Ли Ко'), 'АЛ');
      expect(DsAvatar.initialsOf(''), '');
      expect(DsAvatar.initialsOf(null), '');
    });

    for (final (size, dimension) in [
      (DsAvatarSize.small, 32.0),
      (DsAvatarSize.medium, 40.0),
      (DsAvatarSize.large, 56.0),
      (DsAvatarSize.extraLarge, 80.0),
    ]) {
      testWidgets('${size.name} is a $dimension circle for every content', (
        tester,
      ) async {
        for (final avatar in [
          DsAvatar(size: size, name: 'Бакберди Есентай'),
          DsAvatar(size: size),
          DsAvatar(size: size, image: MemoryImage(_pixel), name: 'Б Е'),
        ]) {
          await pumpAction(tester, avatar, textScale: 2);
          expect(
            tester.getSize(find.byType(DsAvatar)),
            Size.square(dimension),
          );
          expect(find.byType(ClipOval), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('initials on Primary Container, placeholder otherwise', (
      tester,
    ) async {
      await pumpAction(tester, const DsAvatar(name: 'Бакберди Есентай'));
      expect(find.text('БЕ'), findsOneWidget);
      expect(
        _fills(tester, find.byType(DsAvatar)),
        contains(_scheme(tester).primaryContainer),
      );
      expect(find.byType(DsIcon), findsNothing);

      await pumpAction(tester, const DsAvatar(name: '   '));
      final icon = tester.widget<DsIcon>(find.byType(DsIcon));
      expect(icon.icon, DsIcons.person);
      expect(icon.size, DsSize.avatarIconMedium);
      expect(
        _fills(tester, find.byType(DsAvatar)),
        contains(_scheme(tester).surfaceContainerHighest),
      );
    });

    testWidgets('an image that fails falls back to the initials', (
      tester,
    ) async {
      await pumpAction(
        tester,
        DsAvatar(
          image: MemoryImage(Uint8List.fromList([0, 1, 2, 3])),
          name: 'Бакберди Есентай',
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Durations.short4));
      await tester.pump();
      expect(find.text('БЕ'), findsOneWidget);
      expect(find.byType(RawImage), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a loaded image covers the initials', (tester) async {
      final image = MemoryImage(_pixel);
      await pumpAction(tester, DsAvatar(image: image, name: 'Б Е'));
      await tester.runAsync(
        () => precacheImage(image, tester.element(find.byType(DsAvatar))),
      );
      await tester.pump();
      expect(find.byType(RawImage), findsOneWidget);
      final avatar = tester.getRect(find.byType(DsAvatar));
      expect(tester.getRect(find.byType(RawImage)), avatar);
    });

    testWidgets('border, badge at the edge and loading cover', (tester) async {
      await pumpAction(
        tester,
        const DsAvatar(
          size: DsAvatarSize.large,
          name: 'Б Е',
          showBorder: true,
          badge: DsBadge.dot(),
          loading: true,
        ),
      );
      final scheme = _scheme(tester);
      final avatar = tester.getRect(find.byType(ClipOval));
      expect(avatar.size, const Size.square(56));

      final slot = tester.getRect(
        find
            .ancestor(
              of: find.byType(DsBadge),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(slot.size, const Size.square(DsSize.avatarBadgeSlotLarge));
      expect(slot.bottomRight, avatar.bottomRight);
      expect(
        tester.getSize(find.byType(DsBadge)),
        const Size.square(DsSize.badgeDotMedium),
      );

      final border = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(ClipOval),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<ShapeDecoration>()
          .map((decoration) => decoration.shape)
          .whereType<CircleBorder>()
          .single;
      expect(border.side.color, scheme.outlineVariant);
      expect(border.side.width, DsSize.strokeDefault);
      expect(border.side.strokeAlign, BorderSide.strokeAlignInside);

      expect(
        _fills(tester, find.byType(ClipOval)),
        contains(scheme.surfaceContainerHigh),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('the badge slot moves to the start edge in RTL', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: DsAvatar(name: 'Б Е', badge: DsBadge.dot()),
        ),
      );
      final avatar = tester.getRect(find.byType(ClipOval));
      final badge = tester.getCenter(find.byType(DsBadge));
      expect(badge.dx, lessThan(avatar.center.dx));
    });

    testWidgets('is an image named by alt, else by the name', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsAvatar(name: 'Бакберди Есентай', alt: 'Фото профиля'),
      );
      expect(
        tester.getSemantics(find.byType(DsAvatar)),
        matchesSemantics(label: 'Фото профиля', isImage: true),
      );
      await pumpAction(tester, const DsAvatar(name: 'Бакберди Есентай'));
      expect(
        tester.getSemantics(find.byType(DsAvatar)),
        matchesSemantics(label: 'Бакберди Есентай', isImage: true),
      );
      await pumpAction(
        tester,
        const DsAvatar(name: 'Б Е', excludeFromSemantics: true),
      );
      expect(find.bySemanticsLabel('Б Е'), findsNothing);
      handle.dispose();
    });
  });

  group('DsAvatarStack', () {
    List<DsAvatar> people(int count) => [
      for (var i = 0; i < count; i++)
        DsAvatar(
          size: DsAvatarSize.small,
          name: 'Имя $i',
          showBorder: true,
        ),
    ];

    for (final (visible, count) in [
      (DsAvatarStackVisible.three, 3),
      (DsAvatarStackVisible.five, 5),
    ]) {
      testWidgets('${visible.name} overlaps $count avatars by 8', (
        tester,
      ) async {
        await pumpAction(
          tester,
          DsAvatarStack(avatars: people(7), visible: visible),
        );
        expect(find.byType(DsAvatar), findsNWidgets(count));
        final rects = tester
            .widgetList<DsAvatar>(find.byType(DsAvatar))
            .map((avatar) => tester.getRect(find.byWidget(avatar)))
            .toList();
        for (var i = 1; i < rects.length; i++) {
          expect(rects[i].left - rects[i - 1].right, -8);
        }
        expect(rects.last.right - rects.first.left, 32 + 24 * (count - 1));
      });
    }

    testWidgets('fewer people show only those; overflow is text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        DsAvatarStack(
          avatars: people(2),
          visible: DsAvatarStackVisible.five,
          overflow: '+3',
          semanticLabel: 'Имя 0, Имя 1 и ещё 3',
        ),
      );
      expect(find.byType(DsAvatar), findsNWidgets(2));
      expect(find.text('+3'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(DsAvatarStack)),
        matchesSemantics(label: 'Имя 0, Имя 1 и ещё 3', isImage: true),
      );
      handle.dispose();
    });
  });

  group('DsBadge', () {
    for (final (size, dot, count) in [
      (DsBadgeSize.small, 6.0, 16.0),
      (DsBadgeSize.medium, 8.0, 24.0),
    ]) {
      testWidgets('${size.name}: dot $dot, count at least $count', (
        tester,
      ) async {
        for (final tone in DsBadgeTone.values) {
          await pumpAction(tester, DsBadge.dot(size: size, tone: tone));
          expect(tester.getSize(find.byType(DsBadge)), Size.square(dot));
          await pumpAction(tester, DsBadge.count(3, size: size, tone: tone));
          // The test font draws digits as wide as their size; Roboto fits
          // one digit in the minimum.
          final one = tester.getSize(find.byType(DsBadge));
          expect(one.height, count);
          expect(one.width, greaterThanOrEqualTo(count));
          await pumpAction(
            tester,
            DsBadge.count(1000, size: size, tone: tone),
          );
          final wide = tester.getSize(find.byType(DsBadge));
          expect(wide.height, count);
          expect(wide.width, greaterThan(count));
          expect(find.text('99+'), findsOneWidget);
        }
      });
    }

    testWidgets('tones use the Figma roles', (tester) async {
      Future<(Color?, Color?)> paint(DsBadge badge) async {
        await pumpAction(tester, badge);
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(DsBadge),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as ShapeDecoration;
        final text = find.descendant(
          of: find.byType(DsBadge),
          matching: find.byType(Text),
        );
        return (
          decoration.color,
          text.evaluate().isEmpty
              ? null
              : tester.widget<Text>(text).style?.color,
        );
      }

      await pumpAction(tester, const SizedBox());
      final scheme = _scheme(tester);
      expect(await paint(const DsBadge.dot(tone: DsBadgeTone.neutral)), (
        scheme.onSurfaceVariant,
        null,
      ));
      expect(await paint(const DsBadge.dot()), (scheme.primary, null));
      expect(await paint(const DsBadge.dot(tone: DsBadgeTone.error)), (
        scheme.error,
        null,
      ));
      expect(await paint(const DsBadge.count(2)), (
        scheme.error,
        scheme.onError,
      ));
      expect(
        await paint(const DsBadge.count(2, tone: DsBadgeTone.brand)),
        (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
        ),
      );
      expect(
        await paint(const DsBadge.count(2, tone: DsBadgeTone.neutral)),
        (scheme.surfaceContainerHighest, scheme.onSurface),
      );
    });

    testWidgets('a count of 0 or less hides the badge', (tester) async {
      for (final count in [0, -4]) {
        await pumpAction(tester, DsBadge.count(count));
        expect(tester.getSize(find.byType(DsBadge)), Size.zero);
        expect(find.byType(Text), findsNothing);
      }
    });

    testWidgets('adds its count or meaning to the parent label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const MergeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Сообщения'),
              DsBadge.count(123, semanticLabel: '123 непрочитанных'),
            ],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(Row)),
        matchesSemantics(label: 'Сообщения\n123 непрочитанных'),
      );
      await pumpAction(tester, const DsBadge.count(5));
      expect(find.bySemanticsLabel('5'), findsOneWidget);
      await pumpAction(tester, const DsBadge.dot());
      expect(
        tester.getSemantics(find.byType(DsBadge)).label,
        isEmpty,
      );
      handle.dispose();
    });
  });

  group('DsStatusLabel', () {
    testWidgets('layout: min 32, padding 8, gap 8, icon 16, Corner 8', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsStatusLabel(label: 'Ожидает', icon: DsIcons.info),
      );
      final label = tester.getRect(find.byType(DsStatusLabel));
      final icon = tester.getRect(find.byType(DsIcon));
      final text = tester.getRect(find.text('Ожидает'));
      expect(label.height, greaterThanOrEqualTo(32));
      expect(icon.size, const Size.square(16));
      expect(icon.left - label.left, 8);
      expect(text.left - icon.right, 8);
      expect(label.right - text.right, 8);
      final shape =
          (tester
                          .widget<DecoratedBox>(
                            find.descendant(
                              of: find.byType(DsStatusLabel),
                              matching: find.byType(DecoratedBox),
                            ),
                          )
                          .decoration
                      as ShapeDecoration)
                  .shape
              as RoundedRectangleBorder;
      expect(shape.borderRadius, DsShape.radiusSmall);
    });

    testWidgets('the desktop theme drops the strokes and keeps the fills', (
      tester,
    ) async {
      ShapeDecoration decoration() =>
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(DsStatusLabel),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as ShapeDecoration;
      for (final tone in DsStatusTone.values) {
        final label = DsStatusLabel(label: 'Статус', tone: tone);
        await pumpAction(tester, label);
        final fill = decoration().color;
        await pumpAction(
          tester,
          DsDesktopTheme(child: label),
        );
        expect(decoration().color, fill, reason: tone.name);
        expect(
          (decoration().shape as RoundedRectangleBorder).side,
          BorderSide.none,
          reason: tone.name,
        );
      }
    });

    testWidgets('each tone uses its tonal container and stroke', (
      tester,
    ) async {
      await pumpAction(tester, const SizedBox());
      final scheme = _scheme(tester);
      final brand = tester.element(find.byType(Material).first).dsBrand;
      final expected = {
        DsStatusTone.neutral: (
          scheme.surfaceContainerHigh,
          null,
          scheme.onSurface,
        ),
        DsStatusTone.info: (
          scheme.secondaryContainer,
          brand.brand,
          scheme.onSecondaryContainer,
        ),
        DsStatusTone.success: (
          scheme.surfaceContainerHighest,
          scheme.primary,
          scheme.onSurface,
        ),
        DsStatusTone.warning: (
          scheme.tertiaryContainer,
          null,
          scheme.onTertiaryContainer,
        ),
        DsStatusTone.error: (
          scheme.errorContainer,
          null,
          scheme.onErrorContainer,
        ),
      };
      for (final MapEntry(key: tone, value: (fill, stroke, content))
          in expected.entries) {
        await pumpAction(tester, DsStatusLabel(label: 'Статус', tone: tone));
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(DsStatusLabel),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as ShapeDecoration;
        expect(decoration.color, fill, reason: tone.name);
        final side = (decoration.shape as RoundedRectangleBorder).side;
        expect(
          side == BorderSide.none ? null : side.color,
          stroke,
          reason: tone.name,
        );
        expect(
          tester.widget<Text>(find.text('Статус')).style?.color,
          content,
          reason: tone.name,
        );
      }
    });

    testWidgets('hugs; a long label ellipsizes in a bounded width', (
      tester,
    ) async {
      await pumpAction(
        tester,
        const DsStatusLabel(label: 'Активен'),
        layout: (child) => Align(alignment: Alignment.topLeft, child: child),
      );
      expect(
        tester.getSize(find.byType(DsStatusLabel)).width,
        lessThan(200),
      );

      for (final width in [320.0, 1440.0]) {
        await pumpAction(
          tester,
          const DsStatusLabel(label: longLabel, icon: DsIcons.warning),
          width: width,
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        expect(isEllipsized(tester, longLabel), isTrue);
        expect(
          tester.getSize(find.byType(DsStatusLabel)).width,
          lessThanOrEqualTo(width),
        );
      }
    });

    testWidgets('is read as its label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpAction(
        tester,
        const DsStatusLabel(label: 'Заблокирован', icon: DsIcons.warning),
      );
      expect(find.bySemanticsLabel('Заблокирован'), findsOneWidget);
      handle.dispose();
    });
  });
}
