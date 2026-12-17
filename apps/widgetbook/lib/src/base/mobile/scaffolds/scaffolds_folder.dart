import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Mobile / Scaffolds`: the app bars, page header and bottom action
/// bar of page `03 — Base · Mobile`, one use case per Figma variant, each
/// in a stage with a container-width knob. App bars sit in a 360 high page
/// so scroll states can be tried. Sample texts are catalogue content, not
/// app text.
abstract final class ScaffoldsFolder {
  static const String name = 'Scaffolds';

  /// Families in the order of `component-catalog.md` (mobile list).
  static const List<String> families = [
    'AppBar Compact',
    'AppBar Large',
    'AppBar Modal',
    'PageHeader',
    'BottomActionBar',
  ];

  static const String compactTitle = 'Активности';

  static const String largeTitle = 'Главная';

  static const String modalTitle = 'Редактирование';

  static const String cancelLabel = 'Отмена';

  static const String confirmLabel = 'Готово';

  static const String addLabel = 'Добавить';

  static const String moreLabel = 'Ещё действия';

  static const String searchPlaceholder = 'Поиск встреч';

  static const String rowLabel = 'Строка';

  static const String primaryLabel = 'Продолжить';

  static const String secondaryLabel = 'Назад';

  static const String stackedSecondaryLabel = 'Позже';

  static const String longPrimaryLabel = 'Записаться и отметиться сейчас';

  static const String longSecondaryLabel = 'Вернуться к описанию встречи';

  /// Height of the page that holds an app bar.
  static const double pageHeight = 360;

  /// Figma `Layout` of `Mobile/BottomActionBar`: (secondary, stacked).
  static const Map<String, (bool, bool)> bottomBarVariants = {
    'Single': (false, false),
    'Row': (true, false),
    'Stacked': (true, true),
  };

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _compact(),
      _large(),
      _modal(),
      _pageHeader(),
      _bottomActionBar(),
    ],
  );

  /// Figma `Action 1` (Add) and `Action 2` (More).
  static final List<Widget> _allActions = [
    DsIconButton(
      icon: DsIcons.add,
      semanticLabel: addLabel,
      type: DsButtonType.text,
      onPressed: () {},
    ),
    DsIconButton(
      icon: DsIcons.moreVert,
      semanticLabel: moreLabel,
      type: DsButtonType.text,
      onPressed: () {},
    ),
  ];

  /// The `Actions` knob: how many of [_allActions] the bar shows.
  static int _actionCount(BuildContext context) =>
      context.knobs.object.dropdown(
        // Widgetbook knob name. hardcoded-ui-text: allow
        label: 'Actions',
        options: const [0, 1, 2],
        initialOption: 2,
        labelBuilder: (value) => '$value',
      );

  static String _title(BuildContext context, String initial) =>
      // Widgetbook knob name. hardcoded-ui-text: allow
      context.knobs.string(label: 'Title', initialValue: initial);

  static WidgetbookComponent _compact() => WidgetbookComponent(
    name: 'AppBar Compact',
    useCases: [
      for (final scrolled in [false, true])
        WidgetbookUseCase(
          name: scrolled ? 'Scrolled' : 'Default',
          builder: (context) {
            final title = _title(context, compactTitle);
            final showBack = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Navigation',
              initialValue: true,
            );
            final actions = _allActions.take(_actionCount(context)).toList();
            return ActionStage(
              width: ActionKnobs.width(context),
              child: _Page(
                child: _ScrolledPage(
                  offset: scrolled ? pageHeight / 2 : 0,
                  appBar: DsSliverAppBar(
                    title: title,
                    showBack: showBack,
                    onBack: () {},
                    actions: actions,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _large() => WidgetbookComponent(
    name: 'AppBar Large',
    useCases: [
      for (final collapsing in [false, true])
        WidgetbookUseCase(
          name: collapsing ? 'Collapsing' : 'Default',
          builder: (context) {
            final title = _title(context, largeTitle);
            final actions = _allActions.take(_actionCount(context)).toList();
            return ActionStage(
              width: ActionKnobs.width(context),
              child: _Page(
                child: collapsing
                    ? CustomScrollView(
                        slivers: [
                          DsSliverLargeAppBar(
                            title: title,
                            actions: actions,
                          ),
                          const _Rows(),
                        ],
                      )
                    : Scaffold(
                        appBar: DsLargeAppBar(
                          title: title,
                          actions: actions,
                        ),
                        body: const CustomScrollView(slivers: [_Rows()]),
                      ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _modal() => WidgetbookComponent(
    name: 'AppBar Modal',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final title = _title(context, modalTitle);
          final showConfirm = context.knobs.boolean(
            // Widgetbook knob name. hardcoded-ui-text: allow
            label: 'Show Confirm',
            initialValue: true,
          );
          final confirmEnabled = ActionKnobs.enabled(context);
          final loading = ActionKnobs.loading(context);
          return ActionStage(
            width: ActionKnobs.width(context),
            child: _Page(
              child: Scaffold(
                appBar: DsModalAppBar(
                  title: title,
                  cancelLabel: cancelLabel,
                  onCancel: () {},
                  confirmLabel: showConfirm ? confirmLabel : null,
                  onConfirm: confirmEnabled ? () {} : null,
                  confirmLoading: loading,
                ),
                body: const CustomScrollView(slivers: [_Rows()]),
              ),
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _pageHeader() => WidgetbookComponent(
    name: 'PageHeader',
    useCases: [
      for (final large in [true, false])
        WidgetbookUseCase(
          name: large ? 'Large' : 'Compact',
          builder: (context) {
            final title = _title(context, large ? largeTitle : compactTitle);
            final showSearch = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Search',
              initialValue: true,
            );
            final actions = _allActions.take(_actionCount(context)).toList();
            return ActionStage(
              width: ActionKnobs.width(context),
              child: DsPageHeader(
                appBar: large
                    ? DsLargeAppBar(title: title, actions: actions)
                    : DsAppBar(
                        title: title,
                        showBack: true,
                        onBack: () {},
                        actions: actions,
                      ),
                search: showSearch
                    ? const DsSearchBar(placeholder: searchPlaceholder)
                    : null,
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _bottomActionBar() => WidgetbookComponent(
    name: 'BottomActionBar',
    useCases: [
      for (final MapEntry(key: variant, value: (secondary, stacked))
          in bottomBarVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final safeArea = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Safe Area',
              initialValue: true,
            );
            final onPressed = ActionKnobs.onPressed(context);
            final loading = ActionKnobs.loading(context);
            final long = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Long labels',
            );
            final media = MediaQuery.of(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              // A phone's bottom inset, so Show Safe Area has one to keep.
              child: MediaQuery(
                data: media.copyWith(
                  padding: media.padding.copyWith(
                    bottom: DsSpacing.spacing32,
                  ),
                ),
                child: DsBottomActionBar(
                  primary: DsBottomAction(
                    label: long ? longPrimaryLabel : primaryLabel,
                    onPressed: onPressed,
                    loading: loading,
                  ),
                  secondary: secondary
                      ? DsBottomAction(
                          label: long
                              ? longSecondaryLabel
                              : stacked
                              ? stackedSecondaryLabel
                              : secondaryLabel,
                          onPressed: onPressed,
                        )
                      : null,
                  stacked: stacked,
                  safeArea: safeArea,
                ),
              ),
            );
          },
        ),
    ],
  );
}

/// A [ScaffoldsFolder.pageHeight] high page around an app bar.
class _Page extends StatelessWidget {
  const _Page({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: ScaffoldsFolder.pageHeight,
    child: Material(color: context.dsColors.surface, child: child),
  );
}

/// Sample rows to scroll under an app bar.
class _Rows extends StatelessWidget {
  const _Rows();

  @override
  Widget build(BuildContext context) => SliverList.list(
    children: [
      for (var i = 1; i <= 30; i++)
        Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing16),
          child: Text('${ScaffoldsFolder.rowLabel} $i'),
        ),
    ],
  );
}

/// Rows under a sliver [appBar], scrolled to [offset]; owns and disposes
/// its scroll controller.
class _ScrolledPage extends StatefulWidget {
  const _ScrolledPage({required this.offset, required this.appBar});

  final double offset;
  final Widget appBar;

  @override
  State<_ScrolledPage> createState() => _ScrolledPageState();
}

class _ScrolledPageState extends State<_ScrolledPage> {
  late final ScrollController _controller = ScrollController(
    initialScrollOffset: widget.offset,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    controller: _controller,
    slivers: [widget.appBar, const _Rows()],
  );
}
