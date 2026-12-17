import 'package:design_system/design_system.dart';
import 'package:design_system/ui_desktop.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Desktop / Layout`: `Desktop/PageLayout`, `Desktop/SplitPane`
/// and `Desktop/ResizablePanel` of page `02 — Base · Desktop`, one use case
/// per Figma variant. Sample texts are catalogue content, not app text.
abstract final class DesktopLayoutFolder {
  static const String name = 'Layout';

  static const List<String> families = [
    'PageLayout',
    'SplitPane',
    'ResizablePanel',
  ];

  static const String navigationSlot = 'Navigation';

  static const String headerSlot = 'Header';

  static const String bodySlot = 'Body';

  static const String leadingTitle = 'Основная панель';

  static const String trailingTitle = 'Дополнительная панель';

  static const String panelTitle = 'Название панели';

  static const String panelContent =
      'Здесь можно разместить пояснение, список или произвольный контент.';

  /// Figma `Container` of `Desktop/PageLayout`.
  static const Map<String, DsPageContainer> pageVariants = {
    'Reading': DsPageContainer.reading,
    'Standard': DsPageContainer.standard,
    'Wide': DsPageContainer.wide,
  };

  /// Figma `Ratio` of `Desktop/SplitPane`.
  static const Map<String, DsSplitPaneRatio> splitVariants = {
    'Left Wide': DsSplitPaneRatio.leftWide,
    'Balanced': DsSplitPaneRatio.balanced,
    'Right Wide': DsSplitPaneRatio.rightWide,
  };

  /// `Desktop/ResizablePanel` use cases: (expanded, resize edge).
  static const Map<String, (bool, DsPanelResizeEdge)> panelVariants = {
    'Expanded': (true, DsPanelResizeEdge.none),
    'Collapsed': (false, DsPanelResizeEdge.none),
    'Resizable': (true, DsPanelResizeEdge.end),
    'Resizable Start': (true, DsPanelResizeEdge.start),
  };

  /// Page widths of the PageLayout stage: Figma 1440, tablet, compact.
  static const List<double> pageWidths = [1440, 1000, 480];

  static const double pageHeight = 640;

  /// Stand-in widths of the Sidebar and the Rail slots.
  static const double sidebarWidth = 240;

  static const double railWidth = 80;

  static const double splitWidth = 900;

  static const double splitHeight = 360;

  static const double panelStageWidth = 900;

  static List<WidgetbookComponent> components() => [
    _pageLayout(),
    _splitPane(),
    _resizablePanel(),
  ];

  static WidgetbookFolder folder() =>
      WidgetbookFolder(name: name, children: components());

  static WidgetbookComponent _pageLayout() => WidgetbookComponent(
    name: 'PageLayout',
    useCases: [
      for (final MapEntry(key: name, value: container) in pageVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) {
            final width = context.knobs.object.segmented(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Page width',
              options: pageWidths,
              initialOption: pageWidths.first,
              labelBuilder: (value) => value.toStringAsFixed(0),
            );
            final showNavigation = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Navigation',
              initialValue: true,
            );
            final showHeader = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Show Header',
              initialValue: true,
            );
            final scrollable = context.knobs.boolean(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Scrollable',
              initialValue: true,
            );
            return ActionStage(
              width: width,
              child: SizedBox(
                height: pageHeight,
                child: DsPageLayout(
                  container: container,
                  scrollable: scrollable,
                  navigation: showNavigation
                      ? const _Slot(
                          label: navigationSlot,
                          width: sidebarWidth,
                        )
                      : null,
                  compactNavigation: showNavigation
                      ? const _Slot(
                          label: navigationSlot,
                          width: railWidth,
                        )
                      : null,
                  header: showHeader
                      ? const _Slot(
                          label: headerSlot,
                          height: DsSpacing.spacing64,
                        )
                      : null,
                  body: _Slot(
                    label: '$bodySlot · $name',
                    height: scrollable ? pageHeight : null,
                  ),
                ),
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _splitPane() => WidgetbookComponent(
    name: 'SplitPane',
    useCases: [
      for (final MapEntry(key: name, value: ratio) in splitVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: splitWidth,
            child: SizedBox(
              height: splitHeight,
              child: DsSplitPane(
                ratio: ratio,
                leading: const _PanelDemo(
                  title: leadingTitle,
                  initiallyExpanded: true,
                ),
                trailing: const _PanelDemo(
                  title: trailingTitle,
                  initiallyExpanded: true,
                ),
              ),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _resizablePanel() => WidgetbookComponent(
    name: 'ResizablePanel',
    useCases: [
      for (final MapEntry(key: name, value: (expanded, edge))
          in panelVariants.entries)
        WidgetbookUseCase(
          name: name,
          builder: (context) => ActionStage(
            width: edge == DsPanelResizeEdge.none
                ? DsSize.resizablePanelDefaultWidth
                : panelStageWidth,
            child: _PanelDemo(
              title: panelTitle,
              initiallyExpanded: expanded,
              resizeEdge: edge,
              interactive: context.knobs.boolean(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Interactive',
                initialValue: true,
              ),
            ),
          ),
        ),
    ],
  );
}

/// A Figma `.Shared/Internal/SlotPlaceholder`: an outlined box with its
/// slot name.
class _Slot extends StatelessWidget {
  const _Slot({required this.label, this.width, this.height});

  final String label;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colors = context.dsColors;
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: DsShape.radiusMedium,
        ),
        child: Center(
          child: Text(
            label,
            style: context.dsText.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// A resizable panel that owns its expansion (inert when not
/// [interactive]).
class _PanelDemo extends StatefulWidget {
  const _PanelDemo({
    required this.title,
    required this.initiallyExpanded,
    this.resizeEdge = DsPanelResizeEdge.none,
    this.interactive = true,
  });

  final String title;
  final bool initiallyExpanded;
  final DsPanelResizeEdge resizeEdge;

  /// False leaves the header inert (no `onExpandedChanged`).
  final bool interactive;

  @override
  State<_PanelDemo> createState() => _PanelDemoState();
}

class _PanelDemoState extends State<_PanelDemo> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  void didUpdateWidget(_PanelDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initiallyExpanded != widget.initiallyExpanded) {
      _expanded = widget.initiallyExpanded;
    }
  }

  @override
  Widget build(BuildContext context) => DsResizablePanel(
    title: widget.title,
    expanded: _expanded,
    onExpandedChanged: widget.interactive
        ? (value) => setState(() => _expanded = value)
        : null,
    resizeEdge: widget.resizeEdge,
    child: const Text(DesktopLayoutFolder.panelContent),
  );
}
