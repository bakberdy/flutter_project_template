import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DsWindowSize.of', () {
    test('uses the Material 3 width breakpoints', () {
      expect(
        DsWindowSize.of(const Size(599, 900)).width,
        DsWindowWidth.compact,
      );
      expect(
        DsWindowSize.of(const Size(600, 900)).width,
        DsWindowWidth.medium,
      );
      expect(
        DsWindowSize.of(const Size(839, 900)).width,
        DsWindowWidth.medium,
      );
      expect(
        DsWindowSize.of(const Size(840, 900)).width,
        DsWindowWidth.expanded,
      );
    });

    test('a window lower than 480 is short', () {
      expect(DsWindowSize.of(const Size(800, 479)).short, isTrue);
      expect(DsWindowSize.of(const Size(800, 480)).short, isFalse);
    });

    test('a rail serves every window but a compact, tall one', () {
      expect(
        DsWindowSize.of(const Size(360, 800)).usesNavigationRail,
        isFalse,
      );
      expect(DsWindowSize.of(const Size(800, 360)).usesNavigationRail, isTrue);
      expect(
        DsWindowSize.of(const Size(500, 400)).usesNavigationRail,
        isTrue,
      );
      expect(
        DsWindowSize.of(const Size(768, 1024)).usesNavigationRail,
        isTrue,
      );
    });

    test('compares by value', () {
      expect(
        DsWindowSize.of(const Size(700, 900)),
        const DsWindowSize(width: DsWindowWidth.medium, short: false),
      );
    });
  });

  testWidgets('context.dsWindowSize reads the window of the screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late DsWindowSize size;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(1024, 768)),
        child: Builder(
          builder: (context) {
            size = context.dsWindowSize;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(size.width, DsWindowWidth.expanded);
    expect(size.short, isFalse);
  });
}
