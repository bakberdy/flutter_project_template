import 'package:design_system/src/common/lists/internal/ds_list_group_item.dart';
import 'package:design_system/src/common/lists/internal/ds_list_group_note.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/ListGroup` as a sliver whose rows are built lazily, for long
/// lists such as sessions. Same surface, dividers, corners, header and
/// footer as `DsListGroup`; place it in a `CustomScrollView` (inside a
/// `SliverPadding` for the 16 dp screen insets of `Shared/ListView`).
/// Without rows it draws nothing.
class DsSliverListGroup extends StatelessWidget {
  const DsSliverListGroup({
    required this.itemCount,
    required this.itemBuilder,
    this.header,
    this.footer,
    super.key,
  });

  final int itemCount;

  /// Builds row `index`; usually a `DsSettingsRow`.
  final IndexedWidgetBuilder itemBuilder;

  /// Figma `Title` of `Header`; null is `Show Header=false`.
  final String? header;

  /// Figma `Footer`; null is `Show Footer=false`.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 0) return const SliverToBoxAdapter();
    final header = this.header;
    final footer = this.footer;

    return SliverMainAxisGroup(
      slivers: [
        if (header != null)
          SliverPadding(
            padding: const EdgeInsets.only(bottom: DsSpacing.spacing8),
            sliver: SliverToBoxAdapter(
              child: DsListGroupNote(text: header, header: true),
            ),
          ),
        DecoratedSliver(
          decoration: ShapeDecoration(
            color: context.dsColors.surfaceContainerLow,
            shape: DsShape.shapeLarge,
          ),
          sliver: SliverList.builder(
            itemCount: itemCount,
            itemBuilder: (context, index) => DsListGroupItem(
              index: index,
              count: itemCount,
              child: itemBuilder(context, index),
            ),
          ),
        ),
        if (footer != null)
          SliverPadding(
            padding: const EdgeInsets.only(top: DsSpacing.spacing8),
            sliver: SliverToBoxAdapter(
              child: DsListGroupNote(text: footer, header: false),
            ),
          ),
      ],
    );
  }
}
