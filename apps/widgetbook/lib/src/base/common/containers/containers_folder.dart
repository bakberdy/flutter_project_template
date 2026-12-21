import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/data_display/data_display_knobs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Containers`: container, card, divider and callout, one
/// use case per variant, with a container-width and a text-length knob.
/// Sample texts are catalogue content, not app text.
abstract final class ContainersFolder {
  static const String name = 'Containers';

  /// Families in catalogue order.
  static const List<String> families = [
    'Container',
    'Card',
    'Divider',
    'Callout',
    'SectionHeader',
    'ContentWidth',
  ];

  static const String title = 'Title';
  static const String body =
      'A short description of the content. The text wraps to the card width.';
  static const String longBody =
      'A longer description of the content: it explains what the card is '
      'about, what to do next and where to find more details. The text wraps '
      'to the card width and is not cut off.';
  static const String action = 'Learn more';
  static const String overline = 'SPRINGFIELD · OPEN DAILY';
  static const String calloutTitle = 'Your items. Your plans.';
  static const String calloutDescription = 'Everything you need in one place.';
  static const String sectionTitle = 'This week';
  static const String sectionDescription = 'Based on your choices';
  static const String sectionAction = 'All';
  static const String primaryAction = 'Find an item';
  static const String secondaryAction = 'Create an item';

  /// The readable width of `DsContentWidth`: a page or a form.
  static const Map<String, double> contentWidthVariants = {
    'Page': DsSize.pageMaxWidth,
    'Form': DsSize.contentFormMaxWidth,
  };

  /// The appearance of container and card.
  static const Map<String, DsContainerAppearance> appearanceVariants = {
    'Filled': DsContainerAppearance.filled,
    'Outlined': DsContainerAppearance.outlined,
    'Elevated': DsContainerAppearance.elevated,
  };

  /// The inset of the divider.
  static const Map<String, DsDividerInset> dividerVariants = {
    'None': DsDividerInset.none,
    'Start': DsDividerInset.start,
    'Both': DsDividerInset.both,
  };

  /// The size × appearance of the callout.
  static const Map<String, (DsCalloutSize, DsCalloutAppearance)>
  calloutVariants = {
    'Compact Filled': (DsCalloutSize.compact, DsCalloutAppearance.filled),
    'Compact Outlined': (
      DsCalloutSize.compact,
      DsCalloutAppearance.outlined,
    ),
    'Large Filled': (DsCalloutSize.large, DsCalloutAppearance.filled),
    'Large Outlined': (DsCalloutSize.large, DsCalloutAppearance.outlined),
  };

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _container(),
      _card(),
      _divider(),
      _callout(),
      _sectionHeader(),
      _contentWidth(),
    ],
  );

  static String _body(BuildContext context) =>
      DataDisplayKnobs.text(context, body, longBody);

  static WidgetbookComponent _container() => WidgetbookComponent(
    name: 'Container',
    useCases: [
      for (final MapEntry(key: variant, value: appearance)
          in appearanceVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsContainer(
              appearance: appearance,
              title:
                  DataDisplayKnobs.flag(
                    context,
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    'Show title',
                    initialValue: true,
                  )
                  ? title
                  : null,
              body: Text(_body(context)),
              // Widgetbook knob name. hardcoded-ui-text: allow
              actionLabel: DataDisplayKnobs.flag(context, 'Show action')
                  ? action
                  : null,
              onAction: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _card() => WidgetbookComponent(
    name: 'Card',
    useCases: [
      for (final MapEntry(key: variant, value: appearance)
          in appearanceVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsCard(
              appearance: appearance,
              size: context.knobs.object.segmented(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Size',
                options: DsCardSize.values,
                labelBuilder: (value) => value.name,
              ),
              title: title,
              body: Text(_body(context)),
              onTap: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _divider() => WidgetbookComponent(
    name: 'Divider',
    useCases: [
      for (final MapEntry(key: variant, value: inset)
          in dividerVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: DsSpacing.spacing16,
              ),
              child: DsDivider(inset: inset),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _sectionHeader() => WidgetbookComponent(
    name: 'SectionHeader',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: DsSectionHeader(
            title: sectionTitle,
            description:
                // Widgetbook knob name. hardcoded-ui-text: allow
                DataDisplayKnobs.flag(
                  context,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  'Show description',
                  initialValue: true,
                )
                ? DataDisplayKnobs.text(context, sectionDescription, longBody)
                : null,
            actionLabel:
                DataDisplayKnobs.flag(
                  context,
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  'Show action',
                  initialValue: true,
                )
                ? sectionAction
                : null,
            onAction: ActionKnobs.onPressed(context),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _callout() => WidgetbookComponent(
    name: 'Callout',
    useCases: [
      for (final MapEntry(key: variant, value: (size, appearance))
          in calloutVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsCallout(
              size: size,
              appearance: appearance,
              overline:
                  DataDisplayKnobs.flag(
                    context,
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    'Show overline',
                    initialValue: true,
                  )
                  ? overline
                  : null,
              title: calloutTitle,
              description:
                  DataDisplayKnobs.flag(
                    context,
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    'Show description',
                    initialValue: true,
                  )
                  ? DataDisplayKnobs.text(context, calloutDescription, longBody)
                  : null,
              primaryActionLabel:
                  DataDisplayKnobs.flag(
                    context,
                    // Widgetbook knob name. hardcoded-ui-text: allow
                    'Show primary action',
                    initialValue: true,
                  )
                  ? primaryAction
                  : null,
              onPrimaryAction: ActionKnobs.onPressed(context),
              secondaryActionLabel:
                  // Widgetbook knob name. hardcoded-ui-text: allow
                  DataDisplayKnobs.flag(context, 'Show secondary action')
                  ? secondaryAction
                  : null,
              onSecondaryAction: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _contentWidth() => WidgetbookComponent(
    name: 'ContentWidth',
    useCases: [
      for (final MapEntry(key: variant, value: maxWidth)
          in contentWidthVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsContentWidth(
              maxWidth: maxWidth,
              child: DsContainer(
                appearance: DsContainerAppearance.outlined,
                title: title,
                body: Text(_body(context)),
              ),
            ),
          ),
        ),
    ],
  );
}
