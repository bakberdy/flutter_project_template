import 'package:design_system/src/common/actions/ds_button.dart';
import 'package:design_system/src/common/actions/ds_icon_button.dart';
import 'package:design_system/src/common/actions/internal/ds_cell_action_scope.dart';
import 'package:design_system/src/common/display/ds_avatar.dart';
import 'package:design_system/src/desktop/data/ds_table_row_menu.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Kind` of `.Desktop/Internal/TableCell` (Selection is
/// drawn by `DsTable` itself), plus [custom] for any other content.
enum DsTableCellKind { text, date, user, status, actions, custom }

/// One data cell of `DsTable`, returned by a column's `cellBuilder`.
///
/// Padding 8 · 16 (Actions 4 at the end, and at the start what lines the
/// first action up with the column header), content centred vertically in the
/// 64 row:
/// - [DsTableCell.text]: `body/medium` `On Surface`, wrapping onto more
///   lines (the row grows) instead of cutting the text; an optional
///   secondary line (`label/small` `On Surface Variant`, gap 2) and status
///   label.
/// - [DsTableCell.date]: `body/medium` `On Surface`, hugging.
/// - [DsTableCell.user]: a `Shared/Avatar` Small and, gap 12, the name
///   (`body/medium` `On Surface`) over the [secondary] line (`label/small`
///   `On Surface Variant`, gap 2), each wrapping. The avatar
///   is decorative; the name is read.
/// - [DsTableCell.status]: a status slot, for example a
///   `DsStatusLabel` or `DsBadge`.
/// - [DsTableCell.actions]: small buttons, icon buttons or a
///   `DsTableRowMenu`, gap 12; a text button has 8 at its sides here;
///   actions wider than the column wrap onto more lines (gap 8, the row grows).
/// - [DsTableCell.custom]: any content with the default padding.
class DsTableCell extends StatelessWidget {
  /// `Kind=Text`.
  ///
  /// [semanticLabel] is what a screen reader says instead of [value], for a
  /// short code such as `S1`. [secondary] is a second line of the same
  /// fact (a role under a name, a module under an action), and [status] a
  /// `DsStatusLabel` after the value.
  const DsTableCell.text(
    String this.value, {
    this.semanticLabel,
    this.secondary,
    this.emphasized = false,
    this.isAlert = false,
    Widget? status,
    super.key,
  }) : kind = DsTableCellKind.text,
       image = null,
       child = status,
       actions = const [];

  /// `Kind=Date`.
  const DsTableCell.date(String this.value, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
      kind = DsTableCellKind.date,
      secondary = null,
      image = null,
      child = null,
      actions = const [];

  /// `Kind=User`: the [value] name, an optional [secondary] line and the
  /// avatar [image] (initials of [value] while it loads or without one).
  const DsTableCell.user(
    String this.value, {
    this.secondary,
    this.image,
    super.key,
  }) : semanticLabel = null,
       emphasized = false,
       isAlert = false,
       kind = DsTableCellKind.user,
       child = null,
       actions = const [];

  /// `Kind=Status`.
  const DsTableCell.status(Widget this.child, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
      kind = DsTableCellKind.status,
      value = null,
      secondary = null,
      image = null,
      actions = const [];

  /// `Kind=Actions`.
  const DsTableCell.actions(this.actions, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
      kind = DsTableCellKind.actions,
      value = null,
      secondary = null,
      image = null,
      child = null;

  /// Any other content.
  const DsTableCell.custom(Widget this.child, {super.key})
    : semanticLabel = null,
      emphasized = false,
      isAlert = false,
      kind = DsTableCellKind.custom,
      value = null,
      secondary = null,
      image = null,
      actions = const [];

  final DsTableCellKind kind;

  /// Figma `Value`.
  final String? value;

  /// Figma `Secondary` of the User and Text kinds.
  final String? secondary;

  /// Avatar image of the User kind.
  final ImageProvider? image;

  /// Content of the Status and custom kinds; the status of the Text kind.
  final Widget? child;

  /// Buttons of the Actions kind.
  final List<Widget> actions;

  /// `Kind=Text` only: the value in the emphasized weight (the name of the
  /// row).
  final bool emphasized;

  /// `Kind=Text` only: the value in the error colour; the row must still
  /// say why in words.
  final bool isAlert;

  /// `Kind=Text` only: read instead of the value.
  final String? semanticLabel;

  /// The label or glyph of a borderless first action, and the outline of any
  /// other one, start at 16, where the column label starts.
  double get _actionsStart => switch (actions.firstOrNull) {
    DsButton(type: DsButtonType.text) ||
    DsTableRowMenu() ||
    DsIconButton(
      type: DsButtonType.text,
      size: DsButtonSize.small,
    ) => DsSpacing.spacing8,
    DsIconButton(type: DsButtonType.text) => DsSpacing.spacing4,
    _ => DsSpacing.spacing16,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final value = this.value ?? '';
    final primary = text.bodyMedium?.copyWith(color: scheme.onSurface);

    final content = switch (kind) {
      DsTableCellKind.text => _TextContent(
        value: Text(
          value,
          semanticsLabel: semanticLabel,
          style: (emphasized ? context.dsTextEmphasized.bodyMedium : primary)
              ?.copyWith(color: isAlert ? scheme.error : scheme.onSurface),
        ),
        secondary: secondary,
        status: child,
      ),
      DsTableCellKind.date => Text(value, style: primary),
      DsTableCellKind.user => _UserContent(
        name: value,
        secondary: secondary,
        image: image,
      ),
      // A Wrap, so actions that do not fit the column (longer labels in
      // another language) go onto the next line and the row grows, like
      // the text kinds, instead of overflowing.
      DsTableCellKind.actions => DsCellActionScope(
        child: Wrap(
          spacing: DsSpacing.spacing12,
          runSpacing: DsSpacing.spacing8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Each action hugs its content, as it did in a row: a button
            // that fills the width it is given would take a whole line.
            for (final action in actions) IntrinsicWidth(child: action),
          ],
        ),
      ),
      DsTableCellKind.status ||
      DsTableCellKind.custom => child ?? const SizedBox.shrink(),
    };

    return Padding(
      padding: kind == DsTableCellKind.actions
          ? EdgeInsetsDirectional.fromSTEB(
              _actionsStart,
              DsSpacing.spacing8,
              DsSpacing.spacing4,
              DsSpacing.spacing8,
            )
          : const EdgeInsets.symmetric(
              horizontal: DsSpacing.spacing16,
              vertical: DsSpacing.spacing8,
            ),
      child: content,
    );
  }
}

/// The value with its status label after it, over the secondary line.
class _TextContent extends StatelessWidget {
  const _TextContent({
    required this.value,
    required this.secondary,
    required this.status,
  });

  final Widget value;
  final String? secondary;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final secondary = this.secondary;
    final status = this.status;
    if (secondary == null && status == null) return value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpacing.spacing2,
      children: [
        if (status == null)
          value
        else
          Wrap(
            spacing: DsSpacing.spacing8,
            runSpacing: DsSpacing.spacing4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [value, status],
          ),
        if (secondary != null)
          Text(
            secondary,
            style: context.dsText.labelSmall?.copyWith(
              color: context.dsColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _UserContent extends StatelessWidget {
  const _UserContent({
    required this.name,
    required this.secondary,
    required this.image,
  });

  final String name;
  final String? secondary;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final secondary = this.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing12,
      children: [
        DsAvatar(
          size: DsAvatarSize.small,
          image: image,
          name: name,
          excludeFromSemantics: true,
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpacing.spacing2,
            children: [
              Text(
                name,
                style: text.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
              if (secondary != null)
                Text(
                  secondary,
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
