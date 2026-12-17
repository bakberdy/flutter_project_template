import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Actions`: one component per action family of page
/// `01 — Base · Shared`, one use case per Figma variant. Other Figma
/// properties are knobs, with a label-length and a container-width knob on
/// every use case.
abstract final class ActionsFolder {
  static const String name = 'Actions';

  /// Families in the order of `component-catalog.md`.
  static const List<String> families = [
    'Button',
    'IconButton',
    'SplitButton',
    'ButtonGroup',
    'Link',
    'Link/Inline',
    'ToggleIconButton',
    'FAB',
    'Button/Apple',
    'Button/Google',
  ];

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _button(),
      _iconButton(),
      _splitButton(),
      _buttonGroup(),
      _link(),
      _inlineLink(),
      _toggleIconButton(),
      _fab(),
      _apple(),
      _google(),
    ],
  );

  static WidgetbookComponent _button() => WidgetbookComponent(
    name: 'Button',
    useCases: [
      for (final type in DsButtonType.values)
        WidgetbookUseCase(
          name: _title(type.name),
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsButton(
              type: type,
              label: ActionKnobs.label(context),
              size: ActionKnobs.size(context),
              tone: ActionKnobs.tone(context),
              loading: ActionKnobs.loading(context),
              leadingIcon: ActionKnobs.optionalIcon(context, 'Leading icon'),
              trailingIcon: ActionKnobs.optionalIcon(context, 'Trailing icon'),
              expand: ActionKnobs.expand(context),
              onPressed: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _iconButton() => WidgetbookComponent(
    name: 'IconButton',
    useCases: [
      for (final type in DsButtonType.values)
        WidgetbookUseCase(
          name: _title(type.name),
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsIconButton(
              type: type,
              icon: ActionKnobs.icon(context),
              semanticLabel: ActionKnobs.label(context),
              tone: ActionKnobs.tone(context),
              loading: ActionKnobs.loading(context),
              onPressed: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  /// Sample rows of the SplitButton menu (catalogue content).
  static const List<(String, DsIcons)> splitMenuItems = [
    ('Сохранить как черновик', DsIcons.pencil),
    ('Запланировать', DsIcons.clock),
  ];

  static WidgetbookComponent _splitButton() => WidgetbookComponent(
    name: 'SplitButton',
    useCases: [
      for (final (variant, loading) in [('Idle', false), ('Loading', true)])
        WidgetbookUseCase(
          name: variant,
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsSplitButton(
              label: ActionKnobs.label(context),
              menuSemanticLabel: ActionKnobs.menuSemanticLabel(context),
              loading: loading,
              onPressed: ActionKnobs.onPressed(context),
              menuItems: [
                for (final (label, icon) in splitMenuItems)
                  DsMenuItem(label: label, icon: icon, onSelected: () {}),
              ],
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _buttonGroup() => WidgetbookComponent(
    name: 'ButtonGroup',
    useCases: [
      for (final orientation in DsButtonGroupOrientation.values)
        WidgetbookUseCase(
          name: _title(orientation.name),
          builder: (context) {
            final label = ActionKnobs.label(context);
            final onPressed = ActionKnobs.onPressed(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: DsButtonGroup(
                orientation: orientation,
                children: [
                  for (var index = 0; index < 3; index++)
                    DsButton(
                      type: DsButtonType.outlined,
                      label: label,
                      onPressed: onPressed,
                    ),
                ],
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _link() => WidgetbookComponent(
    name: 'Link',
    useCases: [
      for (final size in DsLinkSize.values)
        WidgetbookUseCase(
          name: _title(size.name),
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsLink(
              size: size,
              label: ActionKnobs.label(context),
              showExternalIcon: context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Show external icon',
              ),
              onPressed: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _inlineLink() => WidgetbookComponent(
    name: 'Link/Inline',
    useCases: [
      // `Layout & Resizing`: inside a paragraph the link is an inline span
      // that wraps by words (DsLinkText).
      for (final size in DsLinkSize.values)
        WidgetbookUseCase(
          name: _title(size.name),
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsLinkText(
              size: size,
              parts: [
                const DsPlainPart(inlineBefore),
                DsLinkPart(
                  label: ActionKnobs.label(context),
                  onPressed: ActionKnobs.onPressed(context),
                ),
                const DsPlainPart(inlineAfter),
              ],
            ),
          ),
        ),
    ],
  );

  /// Sample paragraph around an inline link (catalogue content).
  static const String inlineBefore = 'Продолжая, вы принимаете ';
  static const String inlineAfter = ' и подтверждаете, что вам есть 18 лет.';

  static WidgetbookComponent _toggleIconButton() => WidgetbookComponent(
    name: 'ToggleIconButton',
    useCases: [
      for (final selected in [false, true])
        WidgetbookUseCase(
          name: selected ? 'Selected' : 'Unselected',
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsToggleIconButton(
              selected: selected,
              unselectedIcon: DsIcons.bookmark,
              selectedIcon: DsIcons.bookmarkFilled,
              semanticLabel: ActionKnobs.label(context),
              onChanged: ActionKnobs.enabled(context) ? (_) {} : null,
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _fab() => WidgetbookComponent(
    name: 'FAB',
    useCases: [
      for (final type in DsFabType.values)
        WidgetbookUseCase(
          name: _title(type.name),
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsFab(
              type: type,
              icon: ActionKnobs.icon(context),
              label: ActionKnobs.label(context),
              onPressed: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _apple() => WidgetbookComponent(
    name: 'Button/Apple',
    useCases: [
      for (final style in DsAppleButtonStyle.values)
        WidgetbookUseCase(
          name: switch (style) {
            DsAppleButtonStyle.whiteOutline => 'White Outline',
            DsAppleButtonStyle.black => 'Black',
            DsAppleButtonStyle.white => 'White',
          },
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsAppleButton(
              style: style,
              title: ActionKnobs.signInTitle(context),
              onPressed: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _google() => WidgetbookComponent(
    name: 'Button/Google',
    useCases: [
      for (final theme in DsGoogleButtonTheme.values)
        WidgetbookUseCase(
          name: _title(theme.name),
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsGoogleButton(
              theme: theme,
              title: ActionKnobs.signInTitle(context),
              onPressed: ActionKnobs.onPressed(context),
            ),
          ),
        ),
    ],
  );

  static String _title(String name) =>
      '${name[0].toUpperCase()}${name.substring(1)}';
}
