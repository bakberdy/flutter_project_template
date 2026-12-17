import 'package:design_system_widgetbook/src/base/common/actions/actions_folder.dart';
import 'package:design_system_widgetbook/src/base/common/containers/containers_folder.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_folder.dart';
import 'package:design_system_widgetbook/src/base/common/feedback/feedback_folder.dart';
import 'package:design_system_widgetbook/src/base/common/inputs/inputs_folder.dart';
import 'package:design_system_widgetbook/src/base/common/navigation/navigation_folder.dart';
import 'package:design_system_widgetbook/src/base/common/overlays/overlays_folder.dart';
import 'package:design_system_widgetbook/src/base/common/pickers/pickers_folder.dart';
import 'package:design_system_widgetbook/src/base/common/search/search_folder.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_folder.dart';
import 'package:design_system_widgetbook/src/base/common/upload/upload_folder.dart';
import 'package:design_system_widgetbook/src/base/desktop/data/desktop_data_folder.dart';
import 'package:design_system_widgetbook/src/base/desktop/layout/desktop_layout_folder.dart';
import 'package:design_system_widgetbook/src/base/desktop/navigation/desktop_navigation_folder.dart';
import 'package:design_system_widgetbook/src/base/desktop/overlays/desktop_overlays_folder.dart';
import 'package:design_system_widgetbook/src/base/desktop/upload/desktop_upload_folder.dart';
import 'package:design_system_widgetbook/src/base/mobile/navigation/mobile_navigation_folder.dart';
import 'package:design_system_widgetbook/src/base/mobile/overlays/mobile_overlays_folder.dart';
import 'package:design_system_widgetbook/src/base/mobile/scaffolds/scaffolds_folder.dart';
import 'package:design_system_widgetbook/src/base/mobile/upload/mobile_upload_folder.dart';
import 'package:design_system_widgetbook/src/product/common/product_events_places.dart';
import 'package:design_system_widgetbook/src/product/common/product_filters_pickers.dart';
import 'package:design_system_widgetbook/src/product/common/product_folder.dart';
import 'package:design_system_widgetbook/src/product/common/product_messaging_account.dart';
import 'package:design_system_widgetbook/src/product/desktop/attendance/desktop_attendance_folder.dart';
import 'package:design_system_widgetbook/src/product/desktop/filters/desktop_filters_folder.dart';
import 'package:design_system_widgetbook/src/product/desktop/moderation/desktop_moderation_folder.dart';
import 'package:design_system_widgetbook/src/product/desktop/places/desktop_places_folder.dart';
import 'package:design_system_widgetbook/src/product/desktop/shell/desktop_shell_folder.dart';
import 'package:design_system_widgetbook/src/product/mobile/events/mobile_events_folder.dart';
import 'package:design_system_widgetbook/src/product/mobile/filters/mobile_filters_folder.dart';
import 'package:design_system_widgetbook/src/product/mobile/places/mobile_places_folder.dart';
import 'package:design_system_widgetbook/src/product/mobile/shell/mobile_shell_folder.dart';
import 'package:widgetbook/widgetbook.dart';

/// One component folder of the catalogue tree, mirroring the code layout:
/// `Base / <platform> / <category>` for `design_system` and
/// `Product / <platform> / <domain>` for `shared`.
final class CatalogueSection {
  const CatalogueSection(this.root, this.platform, this.name, this.families);

  /// `Base` or `Product`.
  final String root;

  /// `Common`, `Mobile` or `Desktop`.
  final String platform;

  /// The category (base) or domain (product).
  final String name;

  /// The components of the folder, in catalogue order; the `families` of
  /// the folder class that builds them.
  final List<String> families;

  /// The Widgetbook route of [useCase] of [component] in this folder.
  String path(String component, String useCase) => [
    root,
    platform,
    name,
    component,
    useCase,
  ].join('/').replaceAll(' ', '-').toLowerCase();
}

/// The mirrored catalogue tree. The folder classes build the components;
/// [CatalogueTree] places each one by name in its section. Building the
/// tree throws a [StateError] when two components of one `root / platform`
/// share a name, a built component is in no section, or a section lists a
/// component nobody builds.
abstract final class CatalogueTree {
  static const String base = 'Base';
  static const String product = 'Product';
  static const String foundation = 'Foundation';
  static const String common = 'Common';
  static const String mobile = 'Mobile';
  static const String desktop = 'Desktop';

  /// The platform folders, in catalogue order.
  static const List<String> platforms = [common, mobile, desktop];

  static const CatalogueSection actions = CatalogueSection(
    base,
    common,
    ActionsFolder.name,
    ActionsFolder.families,
  );

  static const CatalogueSection inputs = CatalogueSection(
    base,
    common,
    InputsFolder.name,
    InputsFolder.families,
  );

  static const CatalogueSection search = CatalogueSection(
    base,
    common,
    SearchFolder.name,
    SearchFolder.families,
  );

  static const CatalogueSection selection = CatalogueSection(
    base,
    common,
    SelectionFolder.name,
    SelectionFolder.families,
  );

  static const CatalogueSection containers = CatalogueSection(
    base,
    common,
    ContainersFolder.name,
    ContainersFolder.families,
  );

  static const CatalogueSection dataDisplay = CatalogueSection(
    base,
    common,
    DataDisplayFolder.name,
    DataDisplayFolder.families,
  );

  static const CatalogueSection feedback = CatalogueSection(
    base,
    common,
    FeedbackFolder.name,
    FeedbackFolder.families,
  );

  static const CatalogueSection navigation = CatalogueSection(
    base,
    common,
    NavigationFolder.name,
    NavigationFolder.families,
  );

  static const CatalogueSection overlays = CatalogueSection(
    base,
    common,
    OverlaysFolder.name,
    OverlaysFolder.families,
  );

  static const CatalogueSection pickers = CatalogueSection(
    base,
    common,
    PickersFolder.name,
    PickersFolder.families,
  );

  static const CatalogueSection upload = CatalogueSection(
    base,
    common,
    UploadFolder.name,
    UploadFolder.families,
  );

  static const CatalogueSection mobileScaffolds = CatalogueSection(
    base,
    mobile,
    ScaffoldsFolder.name,
    ScaffoldsFolder.families,
  );

  static const CatalogueSection mobileNavigation = CatalogueSection(
    base,
    mobile,
    MobileNavigationFolder.name,
    MobileNavigationFolder.families,
  );

  static const CatalogueSection mobileOverlays = CatalogueSection(
    base,
    mobile,
    MobileOverlaysFolder.name,
    MobileOverlaysFolder.families,
  );

  static const CatalogueSection mobileUpload = CatalogueSection(
    base,
    mobile,
    MobileUploadFolder.name,
    MobileUploadFolder.families,
  );

  static const CatalogueSection desktopData = CatalogueSection(
    base,
    desktop,
    DesktopDataFolder.name,
    DesktopDataFolder.families,
  );

  static const CatalogueSection desktopNavigation = CatalogueSection(
    base,
    desktop,
    DesktopNavigationFolder.name,
    DesktopNavigationFolder.families,
  );

  static const CatalogueSection desktopLayout = CatalogueSection(
    base,
    desktop,
    DesktopLayoutFolder.name,
    DesktopLayoutFolder.families,
  );

  static const CatalogueSection desktopOverlays = CatalogueSection(
    base,
    desktop,
    DesktopOverlaysFolder.name,
    DesktopOverlaysFolder.families,
  );

  static const CatalogueSection desktopUpload = CatalogueSection(
    base,
    desktop,
    DesktopUploadFolder.name,
    DesktopUploadFolder.families,
  );

  static const CatalogueSection account = CatalogueSection(
    product,
    common,
    'Account',
    ProductMessagingAccount.accountFamilies,
  );

  static const CatalogueSection auth = CatalogueSection(
    product,
    common,
    'Auth',
    ProductMessagingAccount.authFamilies,
  );

  static const CatalogueSection events = CatalogueSection(
    product,
    common,
    'Events',
    [
      ...ProductEventsPlaces.eventsFamilies,
      ...ProductFolder.eventsFamilies,
    ],
  );

  static const CatalogueSection filters = CatalogueSection(
    product,
    common,
    'Filters',
    ProductFiltersPickers.families,
  );

  static const CatalogueSection messaging = CatalogueSection(
    product,
    common,
    'Messaging',
    ProductMessagingAccount.messagingFamilies,
  );

  static const CatalogueSection notifications = CatalogueSection(
    product,
    common,
    'Notifications',
    ProductMessagingAccount.notificationsFamilies,
  );

  static const CatalogueSection people = CatalogueSection(
    product,
    common,
    'People',
    ProductFolder.peopleFamilies,
  );

  static const CatalogueSection places = CatalogueSection(
    product,
    common,
    'Places',
    ProductEventsPlaces.placesFamilies,
  );

  static const CatalogueSection profile = CatalogueSection(
    product,
    common,
    'Profile',
    ProductFolder.profileFamilies,
  );

  static const CatalogueSection safety = CatalogueSection(
    product,
    common,
    'Safety',
    ProductMessagingAccount.safetyFamilies,
  );

  static const CatalogueSection mobileEvents = CatalogueSection(
    product,
    mobile,
    MobileEventsFolder.name,
    MobileEventsFolder.families,
  );

  static const CatalogueSection mobileFilters = CatalogueSection(
    product,
    mobile,
    MobileFiltersFolder.name,
    MobileFiltersFolder.families,
  );

  static const CatalogueSection mobilePlaces = CatalogueSection(
    product,
    mobile,
    MobilePlacesFolder.name,
    MobilePlacesFolder.families,
  );

  static const CatalogueSection mobileShell = CatalogueSection(
    product,
    mobile,
    MobileShellFolder.name,
    MobileShellFolder.families,
  );

  static const CatalogueSection desktopAttendance = CatalogueSection(
    product,
    desktop,
    DesktopAttendanceFolder.name,
    DesktopAttendanceFolder.families,
  );

  static const CatalogueSection desktopFilters = CatalogueSection(
    product,
    desktop,
    DesktopFiltersFolder.name,
    DesktopFiltersFolder.families,
  );

  static const CatalogueSection desktopModeration = CatalogueSection(
    product,
    desktop,
    DesktopModerationFolder.name,
    DesktopModerationFolder.families,
  );

  static const CatalogueSection desktopPlaces = CatalogueSection(
    product,
    desktop,
    DesktopPlacesFolder.name,
    DesktopPlacesFolder.families,
  );

  static const CatalogueSection desktopShell = CatalogueSection(
    product,
    desktop,
    DesktopShellFolder.name,
    DesktopShellFolder.families,
  );

  /// Every component folder, in catalogue order.
  static const List<CatalogueSection> sections = [
    actions,
    inputs,
    search,
    selection,
    containers,
    dataDisplay,
    feedback,
    navigation,
    overlays,
    pickers,
    upload,
    mobileScaffolds,
    mobileNavigation,
    mobileOverlays,
    mobileUpload,
    desktopData,
    desktopNavigation,
    desktopLayout,
    desktopOverlays,
    desktopUpload,
    account,
    auth,
    events,
    filters,
    messaging,
    notifications,
    people,
    places,
    profile,
    safety,
    mobileEvents,
    mobileFilters,
    mobilePlaces,
    mobileShell,
    desktopAttendance,
    desktopFilters,
    desktopModeration,
    desktopPlaces,
    desktopShell,
  ];

  /// The components of each `root / platform`, by name; built once.
  static final Map<(String, String), Map<String, WidgetbookComponent>>
  _sources = {
    for (final MapEntry(key: key, value: components) in {
      (base, common): [
        ..._children(ActionsFolder.folder()),
        ..._children(InputsFolder.folder()),
        ..._children(SearchFolder.folder()),
        ..._children(SelectionFolder.folder()),
        ..._children(ContainersFolder.folder()),
        ..._children(DataDisplayFolder.folder()),
        ..._children(FeedbackFolder.folder()),
        ..._children(NavigationFolder.folder()),
        ...OverlaysFolder.components(),
        ...PickersFolder.components(),
        ...UploadFolder.components(),
      ],
      (base, mobile): [
        ..._children(ScaffoldsFolder.folder()),
        ...MobileNavigationFolder.components(),
        ...MobileOverlaysFolder.components(),
        ...MobileUploadFolder.components(),
      ],
      (base, desktop): [
        ...DesktopDataFolder.components(),
        ...DesktopNavigationFolder.components(),
        ...DesktopLayoutFolder.components(),
        ...DesktopOverlaysFolder.components(),
        ...DesktopUploadFolder.components(),
      ],
      (product, mobile): [
        ...MobileEventsFolder.components(),
        ...MobileFiltersFolder.components(),
        ...MobilePlacesFolder.components(),
        ...MobileShellFolder.components(),
      ],
      (product, desktop): [
        ...DesktopAttendanceFolder.components(),
        ...DesktopFiltersFolder.components(),
        ...DesktopModerationFolder.components(),
        ...DesktopPlacesFolder.components(),
        ...DesktopShellFolder.components(),
      ],
      (product, common): [
        ...ProductFolder.components(),
        ...ProductEventsPlaces.components(),
        ...ProductMessagingAccount.components(),
        ...ProductFiltersPickers.components(),
      ],
    }.entries)
      key: indexComponents(key, components),
  };

  static List<WidgetbookComponent> _children(WidgetbookFolder folder) => [
    ...?folder.children?.whereType<WidgetbookComponent>(),
  ];

  /// [components] by name, checked against the sections of [key]: throws
  /// a [StateError] for a duplicate name or a component in no section.
  /// Public for the tree's own tests.
  static Map<String, WidgetbookComponent> indexComponents(
    (String, String) key,
    List<WidgetbookComponent> components,
  ) {
    final (root, platform) = key;
    final byName = <String, WidgetbookComponent>{};
    for (final component in components) {
      if (byName.containsKey(component.name)) {
        throw StateError(
          'Two components named ${component.name} in $root / $platform',
        );
      }
      byName[component.name] = component;
    }
    final listed = {
      for (final section in sections)
        if (section.root == root && section.platform == platform)
          ...section.families,
    };
    for (final name in byName.keys) {
      if (!listed.contains(name)) {
        throw StateError('$name of $root / $platform is in no section');
      }
    }
    return byName;
  }

  /// The folders under `root / platform`, each with its components.
  static List<WidgetbookFolder> folders(String root, String platform) {
    final source = _sources[(root, platform)] ?? const {};
    return [
      for (final section in sections)
        if (section.root == root && section.platform == platform)
          WidgetbookFolder(
            name: section.name,
            children: [
              for (final family in section.families)
                source[family] ??
                    (throw StateError(
                      'No component $family for $root / $platform / '
                      '${section.name}',
                    )),
            ],
          ),
    ];
  }

  /// The Widgetbook route of the foundation [page] (`Base / Foundation`).
  static String pageRoute(String page) => [
    base,
    foundation,
    page,
    page,
  ].join('/').replaceAll(' ', '-').toLowerCase();

  /// The Widgetbook route of [useCase] of [component]: the section of
  /// [root] on one of [platforms] that lists the component. Throws a
  /// [StateError] when none or several sections match; narrow [platforms]
  /// for names used on several platforms (`Pagination`, `PhotoUpload`).
  static String route(
    String component,
    String useCase, {
    String root = base,
    List<String> platforms = CatalogueTree.platforms,
  }) {
    final matches = [
      for (final section in sections)
        if (section.root == root &&
            platforms.contains(section.platform) &&
            section.families.contains(component))
          section,
    ];
    if (matches.length != 1) {
      throw StateError(
        '${matches.length} catalogue sections list $component; '
        'narrow the platforms',
      );
    }
    return matches.single.path(component, useCase);
  }
}
