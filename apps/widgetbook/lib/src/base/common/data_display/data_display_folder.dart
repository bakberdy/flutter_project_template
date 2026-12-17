import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/pending_image.dart';
import 'package:design_system_widgetbook/src/base/common/selection/selection_value_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Data display`: avatars, badges, status labels, the list
/// family, images, galleries and accordions of page `01 — Base · Shared`,
/// one use case per Figma variant (`Interaction` is runtime state), with a
/// container-width and a text-length knob. Rows and accordions react to
/// taps.
abstract final class DataDisplayFolder {
  static const String name = 'Data display';

  /// Families in the order of `component-catalog.md`.
  static const List<String> families = [
    'Avatar',
    'AvatarStack',
    'Badge',
    'StatusLabel',
    'ListItem',
    'ListItem/Settings',
    'ListAction',
    'ListGroup',
    'ListView',
    'ListFooter',
    'Image',
    'Gallery',
    'Accordion',
    'AccordionList',
  ];

  /// Figma `Content` of `Shared/Avatar`.
  static const List<String> avatarVariants = [
    'Image',
    'Initials',
    'Placeholder',
  ];

  /// Figma `Visible` of `Shared/AvatarStack`.
  static const Map<String, DsAvatarStackVisible> stackVariants = {
    'Three': DsAvatarStackVisible.three,
    'Five': DsAvatarStackVisible.five,
  };

  /// Figma `Type` of `Shared/Badge`.
  static const Map<String, DsBadgeType> badgeVariants = {
    'Dot': DsBadgeType.dot,
    'Count': DsBadgeType.count,
  };

  /// Figma `Tone` of `Shared/StatusLabel` with its default icon.
  static const Map<String, (DsStatusTone, DsIcons)> statusVariants = {
    'Neutral': (DsStatusTone.neutral, DsIcons.info),
    'Info': (DsStatusTone.info, DsIcons.info),
    'Success': (DsStatusTone.success, DsIcons.statusSuccess),
    'Warning': (DsStatusTone.warning, DsIcons.warning),
    'Error': (DsStatusTone.error, DsIcons.error),
  };

  /// Figma `Selection` of `Shared/ListItem`.
  static const Map<String, bool> selectionVariants = {
    'Unselected': false,
    'Selected': true,
  };

  /// Figma `Accessory` of `Shared/ListItem/Settings`.
  static const Map<String, DsSettingsAccessory> accessoryVariants = {
    'Chevron': DsSettingsAccessory.chevron,
    'Switch': DsSettingsAccessory.toggle,
    'Check': DsSettingsAccessory.check,
    'None': DsSettingsAccessory.none,
  };

  /// Figma `Tone` of `Shared/ListAction`.
  static const Map<String, DsActionTone> actionVariants = {
    'Primary': DsActionTone.normal,
    'Destructive': DsActionTone.destructive,
  };

  /// Figma `Status` of `Shared/ListFooter`.
  static const Map<String, DsListFooterStatus> footerVariants = {
    'Load More': DsListFooterStatus.loadMore,
    'Loading': DsListFooterStatus.loading,
    'Error': DsListFooterStatus.error,
    'End': DsListFooterStatus.end,
  };

  /// Figma `Status` of `Shared/Image`.
  static const List<String> imageVariants = [
    'Loaded',
    'Loading',
    'Error',
    'Empty',
  ];

  /// Figma `Layout` × `Status` of `Shared/Gallery`.
  static const Map<String, (DsGalleryLayout, DsGalleryStatus)> galleryVariants =
      {
        'Grid': (DsGalleryLayout.grid, DsGalleryStatus.loaded),
        'Carousel': (DsGalleryLayout.carousel, DsGalleryStatus.loaded),
        'Loading': (DsGalleryLayout.grid, DsGalleryStatus.loading),
        'Empty': (DsGalleryLayout.grid, DsGalleryStatus.empty),
        'Error': (DsGalleryLayout.grid, DsGalleryStatus.error),
      };

  /// Figma `Expansion` × `Availability` of `Shared/Accordion`.
  static const Map<String, (bool, bool)> accordionVariants = {
    'Collapsed': (false, true),
    'Expanded': (true, true),
    'Disabled': (false, false),
  };

  /// Figma `Expansion` × `Availability` of `Shared/AccordionList`: mode,
  /// open items, availability.
  static const Map<String, (DsAccordionListMode, Set<int>, bool)>
  accordionListVariants = {
    'All Collapsed': (DsAccordionListMode.single, {}, true),
    'Single Open': (DsAccordionListMode.single, {0}, true),
    'Multiple Open': (DsAccordionListMode.multiple, {0, 2}, true),
    'Disabled': (DsAccordionListMode.single, {}, false),
  };

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _avatar(),
      _avatarStack(),
      _badge(),
      _statusLabel(),
      _listItem(),
      _settingsRow(),
      _listAction(),
      _listGroup(),
      _listView(),
      _listFooter(),
      _image(),
      _gallery(),
      _accordion(),
      _accordionList(),
    ],
  );

  static WidgetbookComponent _avatar() => WidgetbookComponent(
    name: 'Avatar',
    useCases: [
      for (final content in avatarVariants)
        WidgetbookUseCase(
          name: content,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsAvatar(
              size: DataDisplayKnobs.avatarSize(context),
              image: content == 'Image' ? DataDisplayKnobs.photo : null,
              name: content == 'Placeholder' ? null : DataDisplayKnobs.name,
              alt: DataDisplayKnobs.alt,
              // Widgetbook knob name. hardcoded-ui-text: allow
              showBorder: DataDisplayKnobs.flag(context, 'Show border'),
              // Widgetbook knob name. hardcoded-ui-text: allow
              badge: DataDisplayKnobs.flag(context, 'Show badge')
                  ? const DsBadge.dot()
                  : null,
              // Widgetbook knob name. hardcoded-ui-text: allow
              loading: DataDisplayKnobs.flag(context, 'Loading'),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _avatarStack() => WidgetbookComponent(
    name: 'AvatarStack',
    useCases: [
      for (final MapEntry(key: variant, value: visible)
          in stackVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsAvatarStack(
              visible: visible,
              avatars: [
                for (final person in DataDisplayKnobs.people.take(
                  DataDisplayKnobs.peopleCount(context),
                ))
                  DsAvatar(
                    size: DsAvatarSize.small,
                    name: person,
                    showBorder: true,
                  ),
              ],
              // Widgetbook knob name. hardcoded-ui-text: allow
              overflow:
                  DataDisplayKnobs.flag(
                    context,
                    'Show overflow',
                    initialValue: true,
                  )
                  // Sample overflow count. hardcoded-ui-text: allow
                  ? '+3'
                  : null,
              semanticLabel: DataDisplayKnobs.stackLabel,
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _badge() => WidgetbookComponent(
    name: 'Badge',
    useCases: [
      for (final MapEntry(key: variant, value: type) in badgeVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final size = DataDisplayKnobs.badgeSize(context);
            final tone = DataDisplayKnobs.badgeTone(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: type == DsBadgeType.dot
                  ? DsBadge.dot(size: size, tone: tone)
                  : DsBadge.count(
                      DataDisplayKnobs.badgeCount(context),
                      size: size,
                      tone: tone,
                    ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _statusLabel() => WidgetbookComponent(
    name: 'StatusLabel',
    useCases: [
      for (final MapEntry(key: variant, value: (tone, icon))
          in statusVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: _DesktopLook(
              // Widgetbook knob name. hardcoded-ui-text: allow
              enabled: DataDisplayKnobs.flag(context, 'Desktop theme'),
              child: DsStatusLabel(
                label: DataDisplayKnobs.text(
                  context,
                  DataDisplayKnobs.statusLabel,
                  DataDisplayKnobs.longStatusLabel,
                ),
                tone: tone,
                // Widgetbook knob name. hardcoded-ui-text: allow
                icon:
                    DataDisplayKnobs.flag(
                      context,
                      'Show icon',
                      initialValue: true,
                    )
                    ? icon
                    : null,
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _listItem() => WidgetbookComponent(
    name: 'ListItem',
    useCases: [
      for (final MapEntry(key: variant, value: selected)
          in selectionVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: SelectionValueHost<bool>(
              initialValue: selected,
              builder: (context, value, onChanged) => DsListItem(
                label: DataDisplayKnobs.text(
                  context,
                  DataDisplayKnobs.shortTitle,
                  DataDisplayKnobs.longTitle,
                ),
                // Widgetbook knob name. hardcoded-ui-text: allow
                description: DataDisplayKnobs.flag(context, 'Show description')
                    ? DataDisplayKnobs.description
                    : null,
                icon: DsIcons.feedOutline,
                selectedIcon: DsIcons.feedFilled,
                // Widgetbook knob name. hardcoded-ui-text: allow
                badge: DataDisplayKnobs.flag(context, 'Show badge')
                    ? const DsBadge.count(3)
                    : null,
                trailingIcon:
                    DataDisplayKnobs.flag(
                      context,
                      // Widgetbook knob name. hardcoded-ui-text: allow
                      'Show trailing',
                      initialValue: true,
                    )
                    ? DsIcons.arrowForward
                    : null,
                selected: value,
                enabled: ActionKnobs.enabled(context),
                onTap: () => onChanged(!value),
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _settingsRow() => WidgetbookComponent(
    name: 'ListItem/Settings',
    useCases: [
      for (final MapEntry(key: variant, value: accessory)
          in accessoryVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: SelectionValueHost<bool>(
              initialValue: accessory == DsSettingsAccessory.check,
              builder: (context, value, onChanged) => DsListGroup(
                children: [
                  DsSettingsRow(
                    title: DataDisplayKnobs.text(
                      context,
                      DataDisplayKnobs.shortTitle,
                      DataDisplayKnobs.longTitle,
                    ),
                    description:
                        DataDisplayKnobs.flag(
                          context,
                          // Widgetbook knob name. hardcoded-ui-text: allow
                          'Show description',
                        )
                        ? DataDisplayKnobs.description
                        : null,
                    leadingIcon:
                        DataDisplayKnobs.flag(
                          context,
                          // Widgetbook knob name. hardcoded-ui-text: allow
                          'Show leading',
                          initialValue: true,
                        )
                        ? DsIcons.person
                        : null,
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    value: DataDisplayKnobs.flag(context, 'Show value')
                        ? DataDisplayKnobs.value
                        : null,
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    badge: DataDisplayKnobs.flag(context, 'Show badge')
                        ? const DsBadge.count(2)
                        : null,
                    accessory: accessory,
                    tone: DataDisplayKnobs.tone(context),
                    selected: value,
                    onSwitchChanged: onChanged,
                    onTap: accessory == DsSettingsAccessory.toggle
                        ? null
                        : () => onChanged(!value),
                    enabled: ActionKnobs.enabled(context),
                    loading: ActionKnobs.loading(context),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _listAction() => WidgetbookComponent(
    name: 'ListAction',
    useCases: [
      for (final MapEntry(key: variant, value: tone) in actionVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsListGroup(
              children: [
                DsListAction(
                  title: DataDisplayKnobs.text(
                    context,
                    // Sample action title. hardcoded-ui-text: allow
                    'Изменить фото профиля',
                    DataDisplayKnobs.longTitle,
                  ),
                  icon: DsIcons.camera,
                  tone: tone,
                  onPressed: ActionKnobs.enabled(context) ? () {} : null,
                ),
              ],
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _listGroup() => WidgetbookComponent(
    name: 'ListGroup',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final count = DataDisplayKnobs.rowCount(context);
          final title = DataDisplayKnobs.text(
            context,
            DataDisplayKnobs.shortTitle,
            DataDisplayKnobs.longTitle,
          );
          return ActionStage(
            width: ActionKnobs.width(context),
            child: DsListGroup(
              // Widgetbook knob name. hardcoded-ui-text: allow
              header: DataDisplayKnobs.flag(context, 'Show header')
                  ? DataDisplayKnobs.groupHeader
                  : null,
              // Widgetbook knob name. hardcoded-ui-text: allow
              footer: DataDisplayKnobs.flag(context, 'Show footer')
                  ? DataDisplayKnobs.groupFooter
                  : null,
              children: [
                for (final (index, (rowTitle, icon))
                    in DataDisplayKnobs.rows.take(count).indexed)
                  DsSettingsRow(
                    title: index == 0 ? title : rowTitle,
                    leadingIcon: icon,
                    onTap: () {},
                  ),
              ],
            ),
          );
        },
      ),
      // The lazy form of the same Figma group, for long lists inside a
      // `CustomScrollView`.
      WidgetbookUseCase(
        name: 'Sliver',
        builder: (context) {
          final count = DataDisplayKnobs.rowCount(context);
          // Widgetbook knob name. hardcoded-ui-text: allow
          final header = DataDisplayKnobs.flag(context, 'Show header');
          // Widgetbook knob name. hardcoded-ui-text: allow
          final footer = DataDisplayKnobs.flag(context, 'Show footer');
          final rows = DataDisplayKnobs.rows.take(count).toList();
          return ActionStage(
            width: ActionKnobs.width(context),
            child: CustomScrollView(
              shrinkWrap: true,
              slivers: [
                DsSliverListGroup(
                  header: header ? DataDisplayKnobs.groupHeader : null,
                  footer: footer ? DataDisplayKnobs.groupFooter : null,
                  itemCount: rows.length,
                  itemBuilder: (context, index) => DsSettingsRow(
                    title: rows[index].$1,
                    leadingIcon: rows[index].$2,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _listView() => WidgetbookComponent(
    name: 'ListView',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: SelectionValueHost<bool>(
            initialValue: true,
            builder: (context, value, onChanged) => DsListView(
              groups: [
                DsListGroup(
                  children: [
                    DsListAction(
                      // Sample action title. hardcoded-ui-text: allow
                      title: 'Изменить фото профиля',
                      icon: DsIcons.camera,
                      onPressed: () {},
                    ),
                  ],
                ),
                DsListGroup(
                  children: [
                    for (final (title, icon) in DataDisplayKnobs.rows.take(3))
                      DsSettingsRow(
                        title: title,
                        leadingIcon: icon,
                        onTap: () {},
                      ),
                  ],
                ),
                DsListGroup(
                  header: DataDisplayKnobs.groupHeader,
                  footer: DataDisplayKnobs.groupFooter,
                  children: [
                    DsSettingsRow(
                      title: DataDisplayKnobs.shortTitle,
                      leadingIcon: DsIcons.bell,
                      accessory: DsSettingsAccessory.toggle,
                      selected: value,
                      onSwitchChanged: onChanged,
                    ),
                    DsSettingsRow(
                      // Sample row title. hardcoded-ui-text: allow
                      title: 'Язык',
                      leadingIcon: DsIcons.text,
                      value: DataDisplayKnobs.value,
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _listFooter() => WidgetbookComponent(
    name: 'ListFooter',
    useCases: [
      for (final MapEntry(key: variant, value: status)
          in footerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: switch (status) {
              DsListFooterStatus.loadMore => DsListFooter.loadMore(
                label: DataDisplayKnobs.loadMore,
                onPressed: () {},
              ),
              DsListFooterStatus.loading => const DsListFooter.loading(
                text: DataDisplayKnobs.loading,
              ),
              DsListFooterStatus.error => DsListFooter.error(
                message: DataDisplayKnobs.error,
                retryLabel: DataDisplayKnobs.retry,
                onRetry: () {},
              ),
              DsListFooterStatus.end => const DsListFooter.end(
                text: DataDisplayKnobs.end,
              ),
            },
          ),
        ),
    ],
  );

  static WidgetbookComponent _image() => WidgetbookComponent(
    name: 'Image',
    useCases: [
      for (final status in imageVariants)
        WidgetbookUseCase(
          name: status,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsImage(
              image: switch (status) {
                'Loaded' => DataDisplayKnobs.photo,
                'Loading' => const PendingImage(),
                'Error' => DataDisplayKnobs.broken,
                _ => null,
              },
              ratio: DataDisplayKnobs.imageRatio(context),
              alt: DataDisplayKnobs.imageAlt,
              errorMessage: DataDisplayKnobs.text(
                context,
                DataDisplayKnobs.imageError,
                DataDisplayKnobs.longTitle,
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _gallery() => WidgetbookComponent(
    name: 'Gallery',
    useCases: [
      for (final MapEntry(key: variant, value: (layout, status))
          in galleryVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsGallery(
              layout: layout,
              status: status,
              images: [
                for (var i = 0; i < DataDisplayKnobs.photoCount(context); i++)
                  DsGalleryImage(
                    image: DataDisplayKnobs.photo,
                    alt: DataDisplayKnobs.imageAlt,
                  ),
              ],
              // Stands in for story 10's StateView.
              emptyState: const Text(DataDisplayKnobs.galleryEmpty),
              errorState: const Text(DataDisplayKnobs.galleryError),
              onImageTap: (_) {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _accordion() => WidgetbookComponent(
    name: 'Accordion',
    useCases: [
      for (final MapEntry(key: variant, value: (expanded, enabled))
          in accordionVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: SelectionValueHost<bool>(
              initialValue: expanded,
              builder: (context, value, onChanged) => DsAccordion(
                title: DataDisplayKnobs.text(
                  context,
                  DataDisplayKnobs.accordionTitle,
                  DataDisplayKnobs.longTitle,
                ),
                content: const Text(DataDisplayKnobs.accordionAnswer),
                expanded: value,
                onExpansionChanged: enabled ? onChanged : null,
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _accordionList() => WidgetbookComponent(
    name: 'AccordionList',
    useCases: [
      for (final MapEntry(key: variant, value: (mode, open, enabled))
          in accordionListVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsAccordionList(
              // A new variant starts from its own open items.
              key: ValueKey(variant),
              mode: mode,
              initiallyExpanded: open,
              enabled: enabled,
              items: [
                for (final question in DataDisplayKnobs.questions)
                  DsAccordionItem(
                    title: question,
                    content: const Text(DataDisplayKnobs.accordionAnswer),
                  ),
              ],
            ),
          ),
        ),
    ],
  );
}

/// The component as the Web Admin shows it while [enabled].
class _DesktopLook extends StatelessWidget {
  const _DesktopLook({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      enabled ? DsDesktopTheme(child: child) : child;
}
