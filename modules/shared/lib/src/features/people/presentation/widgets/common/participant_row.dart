import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// Figma `Role` of `Product/Shared/ParticipantRow`: what the row is for and
/// which trailing control it has.
enum ParticipantRole {
  /// The event's author; More.
  organizer,

  /// A joined participant; More.
  joined,

  /// A participant who confirmed attendance; More.
  confirmed,

  /// A waitlisted person; the queue position at the start, More.
  waitlisted,

  /// A participant who left; More.
  cancelled,

  /// A join request (BRQ-05 S2); Decline and Approve.
  request,

  /// «Кто был» (BRQ-06 S2); the attendance checkbox.
  attendance;

  bool get _hasMore => switch (this) {
    organizer || joined || confirmed || waitlisted || cancelled => true,
    request || attendance => false,
  };
}

/// `Product/Shared/ParticipantRow`: a person in an event's lists
/// (BRQ-05 S6, BRQ-06 S2).
///
/// Padding 8 vertical (Attendance 4), gap 12 (Request 8), no fill: the
/// waitlist [position] (`title/medium`), `Shared/Avatar` Medium, [name]
/// (`title/medium`) and [caption] (`body/small`, `On Surface Variant`), both
/// one line with ellipsis, then the trailing control of [role]: More Vert
/// ([onMore]), `Button/Text` [declineLabel] + `Button/Primary`
/// [approveLabel] (Small), or `Shared/Checkbox` ([attended]). With [onTap]
/// (open the profile) the row is a button with the standard state layers and
/// focus ring; the trailing controls are separate Tab stops and never tap
/// the row. Decline and Approve are announced with the person's name; when
/// they would leave the name less than `DsSize.participantNameMinWidth`
/// (narrow rows, large text) they move under the name, aligned to the end.
///
/// Role=Attendance («Кто был», BRQ-06 S2): the row tap still opens the
/// profile, and only the checkbox toggles attendance
/// ([onAttendedChanged]).
///
/// Only name, avatar and a status caption are shown (BRQ-05 R11): the
/// caption must not carry a city or a join time, and must be gender-neutral
/// (BRQ-02 R3). [attendanceLocked] is the organizer's own row in «Кто был»:
/// checked and disabled (BRQ-06 R11). Without a width bound the row takes
/// the Figma 408.
class ParticipantRow extends StatelessWidget {
  const ParticipantRow({
    required this.role,
    required this.name,
    this.caption,
    this.avatar,
    this.position,
    this.onTap,
    this.onMore,
    this.moreLoading = false,
    this.declineLabel,
    this.onDecline,
    this.declineLoading = false,
    this.approveLabel,
    this.onApprove,
    this.approveLoading = false,
    this.attended = false,
    this.attendanceLocked = false,
    this.onAttendedChanged,
    super.key,
  }) : assert(
         position == null || position > 0,
         'A waitlist position starts at 1',
       );

  final ParticipantRole role;

  /// Figma `Name`: the display name; the avatar shows its initials when
  /// there is no [avatar].
  final String name;

  /// Figma `Caption`, for example «Участие подтверждено»; null hides it.
  final String? caption;

  final ImageProvider? avatar;

  /// Figma `Position` (Waitlisted only, from 1); null hides it.
  final int? position;

  /// Opens the person's profile.
  final VoidCallback? onTap;

  /// More Vert (Organizer … Cancelled); null hides it. The screen shows it
  /// only to the organizer.
  final VoidCallback? onMore;

  /// More shows the loading state of the action it started (the project
  /// rule: the progress of an action is the loading state of the button
  /// that started it); taps are ignored and the size does not change.
  final bool moreLoading;

  /// `Button/Text` of Role=Request, for example «Отклонить»; null or empty
  /// hides it.
  final String? declineLabel;
  final VoidCallback? onDecline;

  /// Decline shows the loading state; taps are ignored, the size is kept.
  final bool declineLoading;

  /// `Button/Primary` of Role=Request, for example «Одобрить»; null or
  /// empty hides it.
  final String? approveLabel;
  final VoidCallback? onApprove;

  /// Approve shows the loading state; taps are ignored, the size is kept.
  final bool approveLoading;

  /// Checkbox of Role=Attendance.
  final bool attended;

  /// The organizer's own row: checked and disabled (BRQ-06 R11).
  final bool attendanceLocked;

  /// Null disables the checkbox.
  final ValueChanged<bool>? onAttendedChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final caption = this.caption;
    final position = role == ParticipantRole.waitlisted ? this.position : null;
    final onTap = this.onTap;
    final onMore = this.onMore;
    final request = role == ParticipantRole.request;
    final declineLabel = request && (this.declineLabel?.isNotEmpty ?? false)
        ? this.declineLabel
        : null;
    final approveLabel = request && (this.approveLabel?.isNotEmpty ?? false)
        ? this.approveLabel
        : null;
    final gap = request ? DsSpacing.spacing8 : DsSpacing.spacing12;
    final lead = Row(
      spacing: gap,
      children: [
        if (position != null)
          Semantics(
            label: context.l10n.participantPosition(position),
            excludeSemantics: true,
            child: Text(
              position.toString(),
              style: text.titleMedium?.copyWith(color: scheme.onSurface),
            ),
          ),
        DsAvatar(image: avatar, name: name, excludeFromSemantics: true),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium?.copyWith(color: scheme.onSurface),
              ),
              if (caption != null)
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (role._hasMore && onMore != null)
          DsIconButton(
            icon: DsIcons.moreVert,
            semanticLabel: context.l10n.participantMore(name),
            type: DsButtonType.text,
            size: DsButtonSize.small,
            loading: moreLoading,
            onPressed: onMore,
          ),
        if (role == ParticipantRole.attendance)
          DsCheckbox(
            selection: attended || attendanceLocked
                ? DsCheckboxSelection.checked
                : DsCheckboxSelection.unchecked,
            availability: attendanceLocked || onAttendedChanged == null
                ? DsFieldAvailability.disabled
                : DsFieldAvailability.enabled,
            semanticLabel: context.l10n.participantAttended(name),
            onChanged: (value) => onAttendedChanged?.call(value),
          ),
      ],
    );
    final content = Padding(
      padding: EdgeInsets.symmetric(
        vertical: role == ParticipantRole.attendance
            ? DsSpacing.spacing4
            : DsSpacing.spacing8,
      ),
      child: declineLabel == null && approveLabel == null
          ? lead
          : _RequestLayout(
              gap: gap,
              leadMinWidth:
                  DsAvatarSize.medium.dimension +
                  gap +
                  DsSize.participantNameMinWidth,
              textDirection: Directionality.of(context),
              children: [
                lead,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: DsSpacing.spacing8,
                  children: [
                    if (declineLabel != null)
                      Flexible(
                        child: DsButton(
                          label: declineLabel,
                          semanticLabel: context.l10n.participantDecline(name),
                          type: DsButtonType.text,
                          size: DsButtonSize.small,
                          expand: false,
                          loading: declineLoading,
                          onPressed: onDecline,
                        ),
                      ),
                    if (approveLabel != null)
                      Flexible(
                        child: DsButton(
                          label: approveLabel,
                          semanticLabel: context.l10n.participantApprove(name),
                          size: DsButtonSize.small,
                          expand: false,
                          loading: approveLoading,
                          onPressed: onApprove,
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
    return ProductFallbackWidth(
      width: DsSize.productListWidth,
      child: onTap == null
          ? content
          : DsPressable(
              onPressed: onTap,
              shape: DsShape.shapeNone,
              padding: EdgeInsets.zero,
              child: content,
            ),
    );
  }
}

/// Lays out the lead (avatar, name) and the request actions: in one row,
/// vertically centred and [gap] apart, when the actions' natural width
/// leaves the lead at least [leadMinWidth]; otherwise the actions go under
/// the lead (gap 8), aligned to the end. Measures the laid-out buttons
/// (their intrinsic width), so labels, minimum widths and padding come
/// from the buttons themselves. Supports intrinsics and dry layout.
class _RequestLayout extends MultiChildRenderObjectWidget {
  const _RequestLayout({
    required this.gap,
    required this.leadMinWidth,
    required this.textDirection,
    required super.children,
  });

  final double gap;
  final double leadMinWidth;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRequestLayout(gap, leadMinWidth, textDirection);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderRequestLayout)
        ..gap = gap
        ..leadMinWidth = leadMinWidth
        ..textDirection = textDirection;
}

class _RequestParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderRequestLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RequestParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RequestParentData> {
  _RenderRequestLayout(this._gap, this._leadMinWidth, this._textDirection);

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _leadMinWidth;
  double get leadMinWidth => _leadMinWidth;
  set leadMinWidth(double value) {
    if (value == _leadMinWidth) return;
    _leadMinWidth = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _lead =>
      firstChild ?? (throw StateError('The request row has no lead'));
  RenderBox get _actions =>
      lastChild ?? (throw StateError('The request row has no actions'));

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RequestParentData) {
      child.parentData = _RequestParentData();
    }
  }

  /// Natural width of the actions.
  double get _actionsWidth => _actions.getMaxIntrinsicWidth(double.infinity);

  bool _stacked(double width) => _actionsWidth + gap + leadMinWidth > width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _lead.getMinIntrinsicWidth(height),
    _actions.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _lead.getMaxIntrinsicWidth(height) + gap + _actionsWidth;

  @override
  double computeMinIntrinsicHeight(double width) => _height(width, min: true);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width, min: false);

  double _height(double width, {required bool min}) {
    double heightOf(RenderBox box, double w) =>
        min ? box.getMinIntrinsicHeight(w) : box.getMaxIntrinsicHeight(w);
    if (!width.isFinite || !_stacked(width)) {
      final actionsWidth = _actionsWidth;
      return math.max(
        heightOf(_lead, math.max(0, width - gap - actionsWidth)),
        heightOf(_actions, actionsWidth),
      );
    }
    return heightOf(_lead, width) +
        DsSpacing.spacing8 +
        heightOf(_actions, width);
  }

  ({Size lead, Size actions, Size size, bool stacked}) _measure(
    BoxConstraints constraints,
    Size Function(RenderBox box, BoxConstraints constraints) layout,
  ) {
    final width = constraints.maxWidth;
    final stacked = width.isFinite && _stacked(width);
    if (stacked) {
      final lead = layout(_lead, BoxConstraints.tightFor(width: width));
      final actions = layout(_actions, BoxConstraints(maxWidth: width));
      return (
        lead: lead,
        actions: actions,
        size: constraints.constrain(
          Size(width, lead.height + DsSpacing.spacing8 + actions.height),
        ),
        stacked: true,
      );
    }
    final actions = layout(
      _actions,
      BoxConstraints(maxWidth: width.isFinite ? width : double.infinity),
    );
    final leadWidth = width.isFinite
        ? math.max<double>(0, width - gap - actions.width)
        : _lead.getMaxIntrinsicWidth(double.infinity);
    final lead = layout(_lead, BoxConstraints.tightFor(width: leadWidth));
    return (
      lead: lead,
      actions: actions,
      size: constraints.constrain(
        Size(
          leadWidth + gap + actions.width,
          math.max(lead.height, actions.height),
        ),
      ),
      stacked: false,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measure(constraints, (box, c) => box.getDryLayout(c)).size;

  @override
  void performLayout() {
    final result = _measure(constraints, (box, c) {
      box.layout(c, parentUsesSize: true);
      return box.size;
    });
    size = result.size;
    final rtl = textDirection == TextDirection.rtl;
    final leadData = _lead.parentData as _RequestParentData?;
    final actionsData = _actions.parentData as _RequestParentData?;
    if (result.stacked) {
      leadData?.offset = Offset.zero;
      actionsData?.offset = Offset(
        rtl ? 0 : size.width - result.actions.width,
        result.lead.height + DsSpacing.spacing8,
      );
      return;
    }
    final leadX = rtl ? size.width - result.lead.width : 0.0;
    final actionsX = rtl ? 0.0 : size.width - result.actions.width;
    leadData?.offset = Offset(leadX, (size.height - result.lead.height) / 2);
    actionsData?.offset = Offset(
      actionsX,
      (size.height - result.actions.height) / 2,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
