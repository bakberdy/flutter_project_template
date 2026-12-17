import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_folder.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/pending_image.dart';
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// The family components with the widget type each use case shows.
  const families = {
    'Avatar': DsAvatar,
    'AvatarStack': DsAvatarStack,
    'Badge': DsBadge,
    'StatusLabel': DsStatusLabel,
    'ListItem': DsListItem,
    'ListItem/Settings': DsSettingsRow,
    'ListAction': DsListAction,
    'ListGroup': DsListGroup,
    'ListView': DsListView,
    'ListFooter': DsListFooter,
    'Image': DsImage,
    'Gallery': DsGallery,
    'Accordion': DsAccordion,
    'AccordionList': DsAccordionList,
  };

  /// Use cases that show another widget than their family's.
  const useCaseTypes = {'ListGroup/Sliver': DsSliverListGroup};

  List<WidgetbookComponent> components() => [
    ...?DataDisplayFolder.folder().children?.cast<WidgetbookComponent>(),
  ];

  T first<T extends Widget>(WidgetTester tester) =>
      tester.widget<T>(find.byType(T).first);

  test('every data-display family of the catalog has its variants', () {
    final all = components();
    expect(all.map((component) => component.name), families.keys);
    expect(DataDisplayFolder.families, families.keys);
    final useCases = {
      for (final component in all)
        component.name: component.useCases.map((useCase) => useCase.name),
    };
    expect(useCases['Avatar'], ['Image', 'Initials', 'Placeholder']);
    expect(useCases['AvatarStack'], ['Three', 'Five']);
    expect(useCases['Badge'], ['Dot', 'Count']);
    expect(useCases['StatusLabel'], [
      'Neutral',
      'Info',
      'Success',
      'Warning',
      'Error',
    ]);
    expect(useCases['ListItem'], ['Unselected', 'Selected']);
    expect(useCases['ListItem/Settings'], [
      'Chevron',
      'Switch',
      'Check',
      'None',
    ]);
    expect(useCases['ListAction'], ['Primary', 'Destructive']);
    expect(useCases['ListGroup'], ['Default', 'Sliver']);
    expect(useCases['ListView'], ['Default']);
    expect(useCases['ListFooter'], ['Load More', 'Loading', 'Error', 'End']);
    expect(useCases['Image'], ['Loaded', 'Loading', 'Error', 'Empty']);
    expect(useCases['Gallery'], [
      'Grid',
      'Carousel',
      'Loading',
      'Empty',
      'Error',
    ]);
    expect(useCases['Accordion'], ['Collapsed', 'Expanded', 'Disabled']);
    expect(useCases['AccordionList'], [
      'All Collapsed',
      'Single Open',
      'Multiple Open',
      'Disabled',
    ]);
  });

  /// Checks that each use case renders its Figma variant.
  final variants = <String, void Function(WidgetTester, String)>{
    'Avatar/Image': (tester, reason) =>
        expect(first<DsAvatar>(tester).image, isNotNull, reason: reason),
    'Avatar/Placeholder': (tester, reason) =>
        expect(first<DsAvatar>(tester).name, isNull, reason: reason),
    for (final MapEntry(key: name, value: visible)
        in DataDisplayFolder.stackVariants.entries)
      'AvatarStack/$name': (tester, reason) => expect(
        first<DsAvatarStack>(tester).visible,
        visible,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: type)
        in DataDisplayFolder.badgeVariants.entries)
      'Badge/$name': (tester, reason) =>
          expect(first<DsBadge>(tester).type, type, reason: reason),
    for (final MapEntry(key: name, value: (tone, _))
        in DataDisplayFolder.statusVariants.entries)
      'StatusLabel/$name': (tester, reason) =>
          expect(first<DsStatusLabel>(tester).tone, tone, reason: reason),
    for (final MapEntry(key: name, value: selected)
        in DataDisplayFolder.selectionVariants.entries)
      'ListItem/$name': (tester, reason) => expect(
        first<DsListItem>(tester).selected,
        selected,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: accessory)
        in DataDisplayFolder.accessoryVariants.entries)
      'ListItem/Settings/$name': (tester, reason) => expect(
        first<DsSettingsRow>(tester).accessory,
        accessory,
        reason: reason,
      ),
    for (final MapEntry(key: name, value: tone)
        in DataDisplayFolder.actionVariants.entries)
      'ListAction/$name': (tester, reason) =>
          expect(first<DsListAction>(tester).tone, tone, reason: reason),
    for (final MapEntry(key: name, value: status)
        in DataDisplayFolder.footerVariants.entries)
      'ListFooter/$name': (tester, reason) => expect(
        first<DsListFooter>(tester).status,
        status,
        reason: reason,
      ),
    'Image/Loaded': (tester, reason) =>
        expect(first<DsImage>(tester).image, isNotNull, reason: reason),
    'Image/Loading': (tester, reason) {
      expect(
        first<DsImage>(tester).image,
        isA<PendingImage>(),
        reason: reason,
      );
      expect(
        find.byType(CircularProgressIndicator),
        findsOneWidget,
        reason: reason,
      );
    },
    'Image/Error': (tester, reason) => expect(
      first<DsImage>(tester).image,
      DataDisplayKnobs.broken,
      reason: reason,
    ),
    'Image/Empty': (tester, reason) =>
        expect(first<DsImage>(tester).image, isNull, reason: reason),
    for (final MapEntry(key: name, value: (layout, status))
        in DataDisplayFolder.galleryVariants.entries)
      'Gallery/$name': (tester, reason) {
        final gallery = first<DsGallery>(tester);
        expect(gallery.layout, layout, reason: reason);
        expect(gallery.status, status, reason: reason);
      },
    for (final MapEntry(key: name, value: (expanded, enabled))
        in DataDisplayFolder.accordionVariants.entries)
      'Accordion/$name': (tester, reason) {
        final accordion = first<DsAccordion>(tester);
        expect(accordion.expanded, expanded, reason: reason);
        expect(accordion.onExpansionChanged != null, enabled, reason: reason);
      },
    for (final MapEntry(key: name, value: (mode, open, enabled))
        in DataDisplayFolder.accordionListVariants.entries)
      'AccordionList/$name': (tester, reason) {
        final list = first<DsAccordionList>(tester);
        expect(list.mode, mode, reason: reason);
        expect(list.initiallyExpanded, open, reason: reason);
        expect(list.enabled, enabled, reason: reason);
      },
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
          find.byType(
            useCaseTypes['${component.name}/${useCase.name}'] ??
                families[component.name] ??
                Never,
          ),
          findsWidgets,
          reason: path,
        );
        expect(
          tester.widget<ActionStage>(find.byType(ActionStage)).width,
          DsSize.referenceWidthMobile,
          reason: path,
        );
        variants['${component.name}/${useCase.name}']?.call(tester, path);

        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });

  testWidgets('ListGroup/Sliver renders its rows, header and footer', (
    tester,
  ) async {
    final route = '/?path=${CatalogueTree.route('ListGroup', 'Sliver')}';
    await pumpCatalogue(tester, route);
    expect(tester.takeException(), isNull);
    expect(find.byType(DsSettingsRow), findsNWidgets(4));
    for (final (title, _) in DataDisplayKnobs.rows.take(4)) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text(DataDisplayKnobs.groupHeader), findsNothing);
    expect(find.text(DataDisplayKnobs.groupFooter), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());

    await pumpCatalogue(
      tester,
      '$route&knobs={Show%20header:true,Show%20footer:true,Rows:2}',
    );
    final group = tester.widget<DsSliverListGroup>(
      find.byType(DsSliverListGroup),
    );
    expect(group.header, DataDisplayKnobs.groupHeader);
    expect(group.footer, DataDisplayKnobs.groupFooter);
    expect(group.itemCount, 2);
    expect(find.text(DataDisplayKnobs.groupHeader), findsOneWidget);
    expect(find.text(DataDisplayKnobs.groupFooter), findsOneWidget);
    expect(find.byType(DsSettingsRow), findsNWidgets(2));
  });

  testWidgets('Image/Error shows the error icon once the image fails', (
    tester,
  ) async {
    await pumpCatalogue(
      tester,
      '/?path=${CatalogueTree.route('Image', 'Error')}',
    );
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
    }
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widgetList<DsIcon>(
            find.descendant(
              of: find.byType(DsImage),
              matching: find.byType(DsIcon),
            ),
          )
          .map((icon) => icon.icon),
      [DsIcons.error],
    );
  });
}
