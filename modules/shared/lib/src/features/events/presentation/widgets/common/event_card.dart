import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_cover.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';
import 'package:shared/src/features/events/presentation/widgets/common/internal/ticket_perforation.dart';

/// Figma `Status` of `Product/Shared/EventCard`, extended with the join
/// states of BRQ-05 (decision E2); each has the tone of the stub status
/// label. The text of the label is the screen's.
enum EventCardStatus {
  /// Seats left, for example «Осталось 4 места». Warning.
  available(DsStatusTone.warning),

  /// The viewer has joined («Вы идёте»). Success.
  joined(DsStatusTone.success),

  /// The viewer's join request waits for the organizer (BRQ-05 S2). Info.
  requested(DsStatusTone.info),

  /// The viewer is on the waitlist; the position goes in the text (BRQ-05
  /// S3). Info.
  waitlisted(DsStatusTone.info),

  /// No seats; the screen passes «Лист ожидания» when the waitlist is open
  /// (BRQ-03 A1). Neutral.
  full(DsStatusTone.neutral),

  /// The event was cancelled; the whole card is dimmed. Error.
  cancelled(DsStatusTone.error);

  const EventCardStatus(this.tone);

  /// Tone of the `Shared/StatusLabel` of the stub.
  final DsStatusTone tone;
}

/// `Product/Shared/EventCard`: the one event card of the product, a
/// "ticket" (BRQ-03 S1.4).
///
/// No stroke, `Surface Container Lowest`, Corner/Large. Main row (padding
/// 8 · 4 · 8 · 8, gap 8): the media, 96 wide and as tall as the row but
/// never under 140, so a tall body never runs below it (Corner/Medium;
/// [cover] or the mountain art, with the `Scrim` readability gradient), the
/// body (padding
/// 4 vertical, gap 4) — [dateTime] (`title/small`), [title] (`title/
/// medium`, up to 2 lines), the [categoryLabel] and [restrictionLabel]
/// Neutral status labels, `MapPin` + [location], `Person` + [participants]
/// (`body/small`, `On Surface Variant`), the organizer (`Shared/Avatar`
/// Small, [organizerName] `title/small`, [organizerStats] `body/small`)
/// with the [commercialLabel] under the stats — and the Save toggle (Bookmark /
/// BookmarkFilled) when [onSaveChanged] is given. Then the 20 high
/// perforation and the stub (padding 4 · 16 · 10 · 16, `Surface Container`):
/// [day] (`title/medium`), [month] and [weekday] (`title/small`, weekday
/// in `Brand`) and the [statusLabel] in the tone of [status].
///
/// The card is one button ([onTap]); Save and the organizer
/// ([onOrganizerTap], for example null for guests) are separate Tab stops.
/// Optional parts hide when their value is null or empty; without the
/// organizer the [commercialLabel] joins the category and restriction
/// labels.
///
/// A cancelled event keeps its text colours (WCAG AA): only the media is
/// dimmed (65 %), and the card announces «Встреча отменена» before its
/// texts. It stays a button that opens the event, and Save keeps working,
/// so people can still read what happened and drop it from their saved
/// events. The screen
/// formats every text and decides what a viewer may see (no exact location
/// of a private event before joining, BRQ-05 R12). There is no "18+"
/// badge: everyone is 18+; an age restriction is a [restrictionLabel] like
/// «18–35» (BRQ-04 R5). Without a width bound the card takes the Figma 358.
class EventCard extends StatelessWidget {
  const EventCard({
    required this.title,
    required this.dateTime,
    required this.day,
    required this.month,
    required this.weekday,
    required this.status,
    required this.statusLabel,
    this.cover,
    this.coverAlt,
    this.categoryLabel,
    this.restrictionLabel,
    this.location,
    this.participants,
    this.organizerName,
    this.organizerAvatar,
    this.organizerStats,
    this.commercialLabel,
    this.onOrganizerTap,
    this.saved = false,
    this.onSaveChanged,
    this.onTap,
    super.key,
  }) : assert(statusLabel != '', 'An event card needs a status label');

  /// Figma `Title`.
  final String title;

  /// Figma `Date and time`, for example «7 ноября · 08:00».
  final String dateTime;

  /// Stub `Day`, `Month` and `Weekday`, for example «7», «нояб», «сб».
  final String day;
  final String month;
  final String weekday;

  final EventCardStatus status;

  /// Text of the stub status label, for example «Осталось 4 места».
  final String statusLabel;

  /// Figma `Cover`; null shows the mountain art.
  final ImageProvider? cover;

  /// Figma `Alt` of the cover.
  final String? coverAlt;

  /// The event category (BRQ-03 S1.4; decision E1).
  final String? categoryLabel;

  /// Figma `Restriction`, for example «Только для женщин» or «18–35».
  final String? restrictionLabel;

  /// Figma `Location`, for example «Алматы · Сбор у Медеу».
  final String? location;

  /// Figma `Participants`, for example «8 из 12 участников».
  final String? participants;

  /// Figma `Organizer`; null hides the organizer block.
  final String? organizerName;
  final ImageProvider? organizerAvatar;

  /// Figma `Organizer Stats`, for example «24 встречи · явка 80 %» or «—»
  /// before 3 recorded events (BRQ-02 R3).
  final String? organizerStats;

  /// Figma `Commercial` badge text (BRQ-02 R9).
  final String? commercialLabel;

  /// Opens the organizer's profile; null: not tappable.
  final VoidCallback? onOrganizerTap;

  /// Figma `Save` selection.
  final bool saved;

  /// Save toggle; null hides it.
  final ValueChanged<bool>? onSaveChanged;

  /// Opens the event; null: the card is static.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final onTap = this.onTap;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Each part paints its own fill, so the notches of the
        // perforation show what is behind the card.
        Ink(
          color: scheme.surfaceContainerLowest,
          child: _MainRow(card: this),
        ),
        const TicketPerforation(),
        _Stub(
          day: day,
          month: month,
          weekday: weekday,
          status: status,
          statusLabel: statusLabel,
        ),
      ],
    );
    final card = onTap == null
        ? Material(
            type: MaterialType.transparency,
            shape: DsShape.shapeLarge,
            clipBehavior: Clip.antiAlias,
            child: body,
          )
        : DsPressable(
            onPressed: onTap,
            shape: DsShape.shapeLarge,
            padding: EdgeInsets.zero,
            child: body,
          );
    return ProductFallbackWidth(
      width: DsSize.productCardWidth,
      child: card,
    );
  }
}

/// Media, body and Save.
class _MainRow extends StatelessWidget {
  const _MainRow({required this.card});

  final EventCard card;

  @override
  Widget build(BuildContext context) {
    final onSaveChanged = card.onSaveChanged;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DsSpacing.spacing8,
        DsSpacing.spacing8,
        DsSpacing.spacing4,
        DsSpacing.spacing8,
      ),
      // The body and Save set the height (at least the media's 140); the
      // media is pinned to the start edge and fills that height, so the
      // texts never run below a short media. A Stack, not IntrinsicHeight:
      // parts of the body lay out with LayoutBuilder.
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: DsSize.eventCardMedia.width,
            child: _Media(
              cover: card.cover,
              alt: card.coverAlt,
              dimmed: card.status == EventCardStatus.cancelled,
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: DsSize.eventCardMedia.width + DsSpacing.spacing8,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: DsSize.eventCardMedia.height,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DsSpacing.spacing8,
                children: [
                  Expanded(child: _Body(card: card)),
                  if (onSaveChanged != null)
                    DsToggleIconButton(
                      selected: card.saved,
                      unselectedIcon: DsIcons.bookmark,
                      selectedIcon: DsIcons.bookmarkFilled,
                      semanticLabel: context.l10n.eventSave,
                      onChanged: onSaveChanged,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The cover with the readability gradient: 96 wide, the height of the main
/// row and at least 140.
class _Media extends StatelessWidget {
  const _Media({required this.cover, required this.alt, required this.dimmed});

  final ImageProvider? cover;
  final String? alt;

  /// Cancelled event: the media at `DsState.cancelledCard`.
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final scrim = context.dsColors.scrim;
    final media = ClipRRect(
      borderRadius: DsShape.radiusMedium,
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ProductCover(image: cover, alt: alt),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    scrim.withValues(alpha: DsState.mediaGradientTop),
                    scrim.withValues(alpha: DsState.mediaGradientMiddle),
                    scrim.withValues(alpha: DsState.mediaGradientBottom),
                  ],
                  stops: const [0, DsState.mediaGradientMiddleStop, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return dimmed
        ? Opacity(opacity: DsState.cancelledCard, child: media)
        : media;
  }
}

/// Date, title, labels, location, participants and the organizer.
class _Body extends StatelessWidget {
  const _Body({required this.card});

  final EventCard card;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final organizerName = card.organizerName;
    final hasOrganizer = organizerName != null && organizerName.isNotEmpty;
    final labels = [
      for (final label in [
        card.categoryLabel,
        card.restrictionLabel,
        if (!hasOrganizer) card.commercialLabel,
      ])
        if (label != null && label.isNotEmpty) label,
    ];
    final location = card.location;
    final participants = card.participants;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.spacing4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing4,
        children: [
          Semantics(
            // Announced first, also when the caller's status text differs.
            label: card.status == EventCardStatus.cancelled
                ? context.l10n.eventCancelled
                : null,
            child: Text(
              card.dateTime,
              style: text.titleSmall?.copyWith(color: scheme.onSurface),
            ),
          ),
          Text(
            card.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleMedium?.copyWith(color: scheme.onSurface),
          ),
          if (labels.isNotEmpty)
            Wrap(
              spacing: DsSpacing.spacing4,
              runSpacing: DsSpacing.spacing4,
              children: [
                for (final label in labels) DsStatusLabel(label: label),
              ],
            ),
          if (location != null && location.isNotEmpty)
            _MetaRow(icon: DsIcons.mapPin, text: location),
          if (participants != null && participants.isNotEmpty)
            _MetaRow(icon: DsIcons.person, text: participants, maxLines: 1),
          if (hasOrganizer)
            _Organizer(
              name: organizerName,
              avatar: card.organizerAvatar,
              stats: card.organizerStats,
              commercialLabel: card.commercialLabel,
              onTap: card.onOrganizerTap,
            ),
        ],
      ),
    );
  }
}

/// A 16 glyph and a `body/small` `On Surface Variant` line, gap 8.
class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text, this.maxLines});

  final DsIcons icon;
  final String text;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpacing.spacing8,
      children: [
        DsIcon(
          icon,
          size: DsSize.iconSmall,
          color: scheme.onSurfaceVariant,
        ),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: context.dsText.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Avatar, name, stats and the Commercial badge; a separate button when
/// [onTap] is given.
class _Organizer extends StatelessWidget {
  const _Organizer({
    required this.name,
    required this.avatar,
    required this.stats,
    required this.commercialLabel,
    required this.onTap,
  });

  final String name;
  final ImageProvider? avatar;
  final String? stats;
  final String? commercialLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final stats = this.stats;
    final commercialLabel = this.commercialLabel;
    final onTap = this.onTap;
    final content = Row(
      spacing: DsSpacing.spacing12,
      children: [
        DsAvatar(
          size: DsAvatarSize.small,
          image: avatar,
          name: name,
          excludeFromSemantics: true,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(color: scheme.onSurface),
              ),
              if (stats != null && stats.isNotEmpty)
                Text(
                  stats,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              // Under the copy, not beside it: the narrow body keeps the
              // name readable (Figma puts it beside the organizer).
              if (commercialLabel != null && commercialLabel.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: DsSpacing.spacing4),
                  child: DsStatusLabel(label: commercialLabel),
                ),
            ],
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: DsSpacing.spacing4),
      child: onTap == null
          ? content
          : DsPressable(onPressed: onTap, child: content),
    );
  }
}

/// Day, month, weekday and the status label on `Surface Container`.
class _Stub extends StatelessWidget {
  const _Stub({
    required this.day,
    required this.month,
    required this.weekday,
    required this.status,
    required this.statusLabel,
  });

  final String day;
  final String month;
  final String weekday;
  final EventCardStatus status;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final small = text.titleSmall?.copyWith(color: scheme.onSurface);
    return Ink(
      color: scheme.surfaceContainer,
      padding: const EdgeInsetsDirectional.fromSTEB(
        DsSpacing.spacing16,
        DsSpacing.spacing4,
        DsSpacing.spacing16,
        DsSpacing.spacing10,
      ),
      // A status too long to sit beside the date takes its own line and
      // wraps: a cancellation reason is not shown anywhere else on the card.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: DsSpacing.spacing12,
          runSpacing: DsSpacing.spacing4,
          children: [
            Wrap(
              spacing: DsSpacing.spacing4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  day,
                  style: text.titleMedium?.copyWith(color: scheme.onSurface),
                ),
                Text(month, style: small),
                Text(
                  weekday,
                  style: small?.copyWith(color: context.dsBrand.brand),
                ),
              ],
            ),
            DsStatusLabel(
              label: statusLabel,
              tone: status.tone,
              maxLines: null,
            ),
          ],
        ),
      ),
    );
  }
}
