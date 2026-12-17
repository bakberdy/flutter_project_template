import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// The column of a product panel or picker: [header], the [body] and the
/// [footer] with [gap] between them, stretched to the width.
///
/// With a height bound that holds the header and the footer, the body
/// scrolls between them and they stay in view. When the bound is shorter
/// than header and footer together (large text on a short screen), the
/// whole column scrolls instead. Without a height bound (for example
/// inside a scroll view) the column hugs everything.
class PanelColumn extends StatelessWidget {
  const PanelColumn({
    required this.header,
    required this.body,
    required this.footer,
    required this.gap,
    super.key,
  });

  final List<Widget> header;
  final Widget body;
  final Widget footer;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final headerColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: header,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: gap,
            children: [headerColumn, body, footer],
          );
        }
        return SingleChildScrollView(
          primary: false,
          child: _PanelLayout(
            viewport: constraints.maxHeight,
            gap: gap,
            children: [
              headerColumn,
              SingleChildScrollView(primary: false, child: body),
              footer,
            ],
          ),
        );
      },
    );
  }
}

/// Lays header, body and footer one under the other. When header and
/// footer fit in [viewport], the body gets the rest of it at most (it
/// scrolls itself); otherwise every part takes its natural height and the
/// outer scroll view scrolls them all.
class _PanelLayout extends MultiChildRenderObjectWidget {
  const _PanelLayout({
    required this.viewport,
    required this.gap,
    required super.children,
  });

  final double viewport;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPanelLayout(viewport, gap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPanelLayout renderObject,
  ) => renderObject
    ..viewport = viewport
    ..gap = gap;
}

class _PanelParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderPanelLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PanelParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PanelParentData> {
  _RenderPanelLayout(this._viewport, this._gap);

  double _viewport;
  double get viewport => _viewport;
  set viewport(double value) {
    if (value == _viewport) return;
    _viewport = value;
    markNeedsLayout();
  }

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PanelParentData) {
      child.parentData = _PanelParentData();
    }
  }

  @override
  void performLayout() {
    final header = firstChild;
    final body = header == null ? null : childAfter(header);
    final footer = body == null ? null : childAfter(body);
    if (header == null || body == null || footer == null) {
      size = constraints.smallest;
      return;
    }
    final width = constraints.maxWidth;
    final natural = BoxConstraints.tightFor(width: width);
    header.layout(natural, parentUsesSize: true);
    footer.layout(natural, parentUsesSize: true);
    final fixed = header.size.height + footer.size.height + _gap * 2;
    body.layout(
      fixed <= _viewport
          ? BoxConstraints(
              minWidth: width,
              maxWidth: width,
              maxHeight: _viewport - fixed,
            )
          : natural,
      parentUsesSize: true,
    );
    var y = 0.0;
    for (final child in [header, body, footer]) {
      (child.parentData as _PanelParentData?)?.offset = Offset(0, y);
      y += child.size.height + _gap;
    }
    size = constraints.constrain(Size(width, y - _gap));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
