import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// Figma `Type` of `Product/Shared/NotificationItem`, widened to the
/// notification types of BRQ-10 R1 (decision N1), with the 24 glyph.
enum NotificationType {
  /// Reminders and the check-off reminder (N6, N7, N15). `Clock`.
  reminder(DsIcons.clock),

  /// Event changes, cancellation, promotion and review (N3, N4, N5, N8).
  /// `MapPin`.
  update(DsIcons.mapPin),

  /// An invitation to an event (N12). `Person`.
  invitation(DsIcons.person),

  /// Join requests, cases, decisions and exports in My requests (N1, N2,
  /// N10, N11, N14). `Info`.
  request(DsIcons.info),

  /// A new event chat message (N9). `Chats` outline.
  chat(DsIcons.chatsOutline),

  /// Account security (N13). `Settings`.
  account(DsIcons.settings);

  const NotificationType(this.icon);

  /// The 24 leading glyph.
  final DsIcons icon;
}

/// `Product/Shared/NotificationItem`: one item of the Notifications tab
/// (BRQ-10 S3).
///
/// Row padding 16, gap 12, Corner/Medium: the glyph of [type], a column
/// (gap 4) of [title] (`title/medium` while unread, `label/large` once
/// read), [eventTitle] (`title/medium`), [message] (`body/medium`) and
/// [time] (`body/small`, both `On Surface Variant`). Unread items sit on
/// `Surface Container` with an 8 `Primary` dot at the end and are
/// announced «Не прочитано» (decision N2); read items sit on `Surface`.
/// The whole item opens its target through [onTap] (the screen marks it
/// read); without [onTap] it is static. Every text is the screen's.
/// Without a width bound the item takes the Figma 560.
class NotificationItem extends StatelessWidget {
  const NotificationItem({
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    this.eventTitle,
    this.read = false,
    this.onTap,
    super.key,
  });

  final NotificationType type;

  /// For example «Подтвердите участие».
  final String title;

  /// Figma `Event`; empty or null hides the line.
  final String? eventTitle;

  /// Figma `Message`.
  final String message;

  /// Figma `Time`, for example «5 минут назад».
  final String time;

  /// Figma `Read=Read`.
  final bool read;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final eventTitle = this.eventTitle;
    final onTap = this.onTap;
    const shape = DsShape.shapeMedium;
    final body = Ink(
      color: read ? scheme.surface : scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.spacing16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DsSpacing.spacing12,
          children: [
            DsIcon(type.icon, color: scheme.onSurface),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: DsSpacing.spacing4,
                children: [
                  Text(
                    title,
                    style: (read ? text.labelLarge : text.titleMedium)
                        ?.copyWith(color: scheme.onSurface),
                  ),
                  if (eventTitle != null && eventTitle.isNotEmpty)
                    Text(
                      eventTitle,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  Text(
                    message,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    time,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!read)
              Padding(
                padding: const EdgeInsets.only(top: DsSpacing.spacing8),
                // The dot carries the unread state for screen readers.
                child: Semantics(
                  label: context.l10n.notificationUnread,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.primary,
                      shape: const CircleBorder(),
                    ),
                    child: const SizedBox.square(
                      dimension: DsSize.badgeDotMedium,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return ProductFallbackWidth(
      width: DsSize.productPanelWidth,
      child: onTap == null
          ? Semantics(
              container: true,
              child: Material(
                type: MaterialType.transparency,
                shape: shape,
                clipBehavior: Clip.antiAlias,
                child: body,
              ),
            )
          : DsPressable(
              onPressed: onTap,
              shape: shape,
              padding: EdgeInsets.zero,
              child: body,
            ),
    );
  }
}
