import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/profile/presentation/widgets/common/internal/attendance_meter.dart';

import '../../../../../../../design_system/test/support/package_assets.dart';
import '../../../../../support/product_harness.dart';

const _how = 'Как считаем — только встречи с отметкой явки';
const _note = 'покажем после 3 встреч с отметкой явки';

ProfileReputation _reputation({
  RateState rate = RateState.shown,
  String? cancellationsNote = '+1 форс-мажор',
}) => ProfileReputation(
  rate: rate,
  rateValue: '80 %',
  rateMeterValue: 8,
  rateLabel: 'явка на встречах человека',
  rateNote: rate == RateState.pending ? _note : null,
  cancellations: '1',
  cancellationsLabel: 'отмена за 90 дней',
  cancellationsNote: cancellationsNote,
);

ProfileStats _stats({
  ProfileReputation? reputation,
  VoidCallback? onHow,
}) => ProfileStats(
  created: '24',
  createdLabel: 'встреч создано',
  attended: '31',
  attendedLabel: 'встреч посещено',
  reputation: reputation,
  howLabel: _how,
  onHow: onHow,
);

void main() {
  usePackageAssets();
  final theme = DsTheme.light();
  final stats = find.byType(ProfileStats);

  testWidgets('tiles: Surface Container, padding 16, Figma styles', (
    tester,
  ) async {
    await pumpProduct(tester, _stats(reputation: _reputation()));
    final value = tester.widget<Text>(find.text('24'));
    expect(value.style?.fontSize, theme.textTheme.headlineLarge?.fontSize);
    expect(value.style?.color, theme.colorScheme.onSurface);
    final label = tester.widget<Text>(find.text('встреч создано'));
    expect(label.style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
    expect(label.style?.color, theme.colorScheme.onSurfaceVariant);
    final note = tester.widget<Text>(find.text('+1 форс-мажор'));
    expect(note.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
    final tile = find.ancestor(
      of: find.text('24'),
      matching: find.byType(DecoratedBox),
    );
    final decoration =
        tester.widget<DecoratedBox>(tile.first).decoration as BoxDecoration;
    expect(decoration.color, theme.colorScheme.surfaceContainer);
    expect(decoration.borderRadius, DsShape.radiusLarge);
    expect(
      tester.getTopLeft(find.text('24')) - tester.getTopLeft(stats),
      const Offset(16, 16),
    );
    // Two equal columns with gap 8.
    expect(
      tester.getTopLeft(find.text('31')).dx -
          tester.getTopLeft(find.text('24')).dx,
      (408 - 8) / 2 + 8,
    );
    // Tiles of a row share the height of the taller one.
    final rate = tester.getRect(
      find
          .ancestor(of: find.text('80 %'), matching: find.byType(DecoratedBox))
          .first,
    );
    final cancellations = tester.getRect(
      find
          .ancestor(of: find.text('1'), matching: find.byType(DecoratedBox))
          .first,
    );
    expect(rate.height, cancellations.height);
  });

  testWidgets('shown rate: value and meter', (tester) async {
    await pumpProduct(tester, _stats(reputation: _reputation()));
    expect(find.text('80 %'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('8 из 10')), findsOneWidget);
  });

  testWidgets('pending rate: dash and note, no meter (BRQ-02 R3)', (
    tester,
  ) async {
    await pumpProduct(
      tester,
      _stats(reputation: _reputation(rate: RateState.pending)),
    );
    expect(find.text('80 %'), findsNothing);
    expect(find.text('—'), findsOneWidget);
    expect(find.text(_note), findsOneWidget);
    expect(find.byType(AttendanceMeter), findsNothing);
  });

  testWidgets('no reputation omits the second row; link needs a callback', (
    tester,
  ) async {
    await pumpProduct(tester, _stats());
    expect(find.text('отмена за 90 дней'), findsNothing);
    expect(find.byType(DsLink), findsNothing);
    var how = 0;
    await pumpProduct(tester, _stats(onHow: () => how++));
    await tester.tap(find.text(_how));
    expect(how, 1);
  });

  testWidgets('an empty link label hides like null', (tester) async {
    await pumpProduct(
      tester,
      ProfileStats(
        created: '24',
        createdLabel: 'встреч создано',
        attended: '31',
        attendedLabel: 'встреч посещено',
        howLabel: '',
        onHow: () {},
      ),
    );
    expect(find.byType(DsLink), findsNothing);
  });

  test('reputations compare by value', () {
    expect(_reputation(), _reputation());
    expect(_reputation().hashCode, _reputation().hashCode);
    expect(_reputation(), isNot(_reputation(rate: RateState.pending)));
    expect(_reputation(), isNot(_reputation(cancellationsNote: null)));
  });

  testWidgets('a tile reads as one', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpProduct(tester, _stats());
    expect(find.bySemanticsLabel('24\nвстреч создано'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('unbounded width: Figma 408', (tester) async {
    await pumpProduct(tester, _stats(), width: null);
    expect(tester.getSize(stats).width, 408);
  });

  productGoldens(
    'profile_stats',
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing24,
      children: [
        _stats(reputation: _reputation(), onHow: () {}),
        _stats(
          reputation: _reputation(
            rate: RateState.pending,
            cancellationsNote: null,
          ),
        ),
      ],
    ),
  );
}
