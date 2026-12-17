import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/illustrations/cover_art_illustration.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';
import 'package:shared/src/common/presentation/widgets/overscroll_pin.dart';

/// Figma `View` of `Product/Shared/ProfileHeader`.
enum ProfileView {
  /// Someone else's profile: Back and More on the cover.
  other,

  /// The user's own profile: cover action, Settings, camera badge, Edit.
  own,
}

/// Figma `Upload` of `Product/Shared/ProfileHeader` (own view only).
enum ProfileUpload {
  none,

  /// The avatar shows its loading state.
  avatar,

  /// The cover is dimmed (`Scrim` 32 %) and the cover action shows its
  /// loading state.
  cover,
}

/// `Product/Shared/ProfileHeader`: the top of a profile (BRQ-02 S1, S9).
///
/// Column gap 12: the cover (3 : 1, the crop of BRQ-02 R12 — Figma draws
/// 440 × 200; [cover] photo on `Surface Container High`, or the default
/// mountain art `DsCoverArt`, also when the photo fails) with a row of
/// actions at 12 · 16 — Other: Back and More; Own: the `Button/Secondary`
/// Small [coverActionLabel] and Settings (icon buttons Text on the default
/// cover, Secondary on a photo) — and the avatar row reaching a fifth of
/// the cover height into it (Figma 40 of 200): an 88 `Surface` ring around
/// `Shared/Avatar` Extra Large, the 28 `Primary` camera badge (Own) and the
/// `Button/Outlined` Small [editLabel] at the end (Own); then the identity
/// column (padding 0 · 16, gap 4): [name] (`headline/medium`) with the
/// [commercialLabel] status label (BRQ-02 R9) and [meta] (`body/medium`,
/// `On Surface Variant`).
///
/// In the own view the avatar ([onAvatarTap]) and the cover ([onCoverTap])
/// open the photo actions (BRQ-02 R14); in the other view the avatar opens
/// the photo itself (BRQ-02 S9.6). The cover itself reacts to pointers
/// only; keyboard and screen-reader users reach the same action through
/// the cover-action button, so pass [coverActionLabel] with [onCoverTap].
/// Each part is inert while its photo uploads; a cover upload shows as the
/// loading state of the cover action. Phone, age, exact
/// location and reliability never go in [meta] (BRQ-02 R1). An empty
/// [commercialLabel] hides like null. Without a width bound the header
/// takes the Figma 440.
///
/// While the scroll view above is pulled past its start (pull to refresh),
/// the cover and the avatar stay in place and the identity column moves
/// down; [coverExtent] is the height of the cover, the line the refresh
/// spinner slides out of (the indicator's `edgeOffset`). [refreshing] opens
/// a gap below it for the refresh spinner.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    required this.name,
    this.view = ProfileView.other,
    this.meta,
    this.commercialLabel,
    this.avatar,
    this.cover,
    this.coverAlt,
    this.upload = ProfileUpload.none,
    this.uploadProgress,
    this.coverActionLabel,
    this.onCoverTap,
    this.onAvatarTap,
    this.editLabel,
    this.onEdit,
    this.onSettings,
    this.onBack,
    this.onMore,
    this.refreshing = false,
    super.key,
  });

  /// Height of the cover for a header [width] wide: the line the refresh
  /// spinner slides out of while the page is pulled down.
  static double coverExtent(double width) => width / DsSize.profileCoverAspect;

  /// Room under the cover and avatar for the refresh spinner.
  static const double refreshGap = DsSpacing.spacing40;

  final ProfileView view;

  /// Figma `Name`.
  final String name;

  /// Figma `Meta`: city, time in the app, languages; null hides it.
  final String? meta;

  /// Figma `Show Commercial`: the Commercial badge text; null hides it.
  final String? commercialLabel;

  final ImageProvider? avatar;

  /// Figma `Cover Image`; null is `Cover=Default`.
  final ImageProvider? cover;

  /// Figma `Cover Alt` (BRQ-02 R12).
  final String? coverAlt;

  /// Own view only.
  final ProfileUpload upload;

  /// 0–1; null is indeterminate.
  final double? uploadProgress;

  /// For example «Добавить обложку» / «Изменить обложку» (own view).
  final String? coverActionLabel;

  /// Opens the cover actions (own view): the cover and its button.
  final VoidCallback? onCoverTap;

  /// Own view: opens the avatar actions. Other view: opens the photo full
  /// screen (BRQ-02 S9.6, AC19); null keeps the avatar inert.
  final VoidCallback? onAvatarTap;

  /// For example «Редактировать» (own view).
  final String? editLabel;
  final VoidCallback? onEdit;

  /// Settings icon button (own view); null hides it.
  final VoidCallback? onSettings;

  /// Back icon button (other view); null hides it.
  final VoidCallback? onBack;

  /// More icon button (other view); null hides it.
  final VoidCallback? onMore;

  /// The page is reloading: the identity column makes room for the spinner
  /// under the cover and avatar.
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final own = view == ProfileView.own;
    final upload = own ? this.upload : ProfileUpload.none;
    final meta = this.meta;
    final commercialLabel = this.commercialLabel?.isEmpty ?? true
        ? null
        : this.commercialLabel;
    return ProductFallbackWidth(
      width: DsSize.referenceWidthMobile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing12,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final coverHeight =
                  constraints.maxWidth / DsSize.profileCoverAspect;
              final overlap = coverHeight * DsSize.profileAvatarOverlapShare;
              return OverscrollPin(
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: coverHeight,
                          child: _Cover(
                            cover: cover,
                            coverAlt: coverAlt,
                            uploading: upload == ProfileUpload.cover,
                            onTap: own && upload != ProfileUpload.cover
                                ? onCoverTap
                                : null,
                          ),
                        ),
                        SizedBox(height: DsSize.profileAvatarRing - overlap),
                      ],
                    ),
                    PositionedDirectional(
                      // Below the status bar and the camera cut-out.
                      top:
                          MediaQuery.paddingOf(context).top +
                          DsSpacing.spacing12,
                      start: DsSpacing.spacing16,
                      end: DsSpacing.spacing16,
                      child: _TopActions(
                        own: own,
                        onPhoto: cover != null,
                        coverActionLabel: coverActionLabel,
                        onCoverAction: onCoverTap,
                        coverUploading: upload == ProfileUpload.cover,
                        onSettings: onSettings,
                        onBack: onBack,
                        onMore: onMore,
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 0,
                      start: DsSpacing.spacing16,
                      end: DsSpacing.spacing16,
                      child: _AvatarRow(
                        name: name,
                        avatar: avatar,
                        own: own,
                        uploading: upload == ProfileUpload.avatar,
                        progress: uploadProgress,
                        onAvatarTap: upload != ProfileUpload.avatar
                            ? onAvatarTap
                            : null,
                        editLabel: own ? editLabel : null,
                        onEdit: onEdit,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          AnimatedPadding(
            duration: DsMotion.durationMedium,
            curve: DsMotion.easingStandard,
            padding: EdgeInsetsDirectional.only(
              start: DsSpacing.spacing16,
              end: DsSpacing.spacing16,
              top: refreshing ? refreshGap : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: DsSpacing.spacing4,
              children: [
                Wrap(
                  spacing: DsSpacing.spacing8,
                  runSpacing: DsSpacing.spacing4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        name,
                        style: text.headlineMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (commercialLabel != null)
                      DsStatusLabel(label: commercialLabel),
                  ],
                ),
                if (meta != null)
                  Text(
                    meta,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The cover: photo or mountain art, the upload scrim and progress, and in
/// the own view a button opening the cover actions.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.cover,
    required this.coverAlt,
    required this.uploading,
    required this.onTap,
  });

  final ImageProvider? cover;
  final String? coverAlt;
  final bool uploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final cover = this.cover;
    final coverAlt = this.coverAlt;
    final onTap = this.onTap;
    final hasAlt = coverAlt != null && coverAlt.isNotEmpty;
    final art = cover == null
        ? const DsCoverArt(CoverArtIllustration())
        : ColoredBox(
            color: scheme.surfaceContainerHigh,
            child: Image(
              image: cover,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: hasAlt ? coverAlt : null,
              excludeFromSemantics: !hasAlt,
              // The art stands in for the photo, so it keeps the alt text.
              errorBuilder: (context, error, stackTrace) => Semantics(
                image: hasAlt,
                label: hasAlt ? coverAlt : null,
                excludeSemantics: !hasAlt,
                child: const DsCoverArt(CoverArtIllustration()),
              ),
            ),
          );
    final layers = Stack(
      fit: StackFit.expand,
      children: [
        art,
        if (uploading)
          ColoredBox(
            color: scheme.scrim.withValues(alpha: DsState.overlayScrim),
          ),
      ],
    );
    if (onTap == null) return layers;
    // Pointers only: the cover-action button is the one focusable,
    // announced control for the same action.
    return ExcludeFocus(
      child: ExcludeSemantics(
        child: DsPressable(
          onPressed: onTap,
          shape: DsShape.shapeNone,
          padding: EdgeInsets.zero,
          child: SizedBox.expand(child: layers),
        ),
      ),
    );
  }
}

/// The actions on the cover: Back · More (other view) or the cover action
/// and Settings (own view).
class _TopActions extends StatelessWidget {
  const _TopActions({
    required this.own,
    required this.onPhoto,
    required this.coverActionLabel,
    required this.onCoverAction,
    required this.coverUploading,
    required this.onSettings,
    required this.onBack,
    required this.onMore,
  });

  final bool own;
  final bool onPhoto;
  final String? coverActionLabel;
  final VoidCallback? onCoverAction;
  final bool coverUploading;
  final VoidCallback? onSettings;
  final VoidCallback? onBack;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final type = onPhoto ? DsButtonType.secondary : DsButtonType.text;
    final coverActionLabel = this.coverActionLabel;
    final onSettings = this.onSettings;
    final onBack = this.onBack;
    final onMore = this.onMore;
    return Row(
      spacing: DsSpacing.spacing8,
      children: [
        if (!own && onBack != null)
          DsIconButton(
            icon: DsIcons.arrowBack,
            semanticLabel: context.l10n.profileBack,
            type: type,
            onPressed: onBack,
          ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: own && coverActionLabel != null
                ? DsButton(
                    label: coverActionLabel,
                    type: DsButtonType.secondary,
                    size: DsButtonSize.small,
                    expand: false,
                    loading: coverUploading,
                    onPressed: onCoverAction,
                  )
                : null,
          ),
        ),
        if (own && onSettings != null)
          DsIconButton(
            icon: DsIcons.settings,
            semanticLabel: context.l10n.profileSettings,
            type: type,
            onPressed: onSettings,
          ),
        if (!own && onMore != null)
          DsIconButton(
            icon: DsIcons.moreVert,
            semanticLabel: context.l10n.profileMore,
            type: type,
            onPressed: onMore,
          ),
      ],
    );
  }
}

/// The avatar in its `Surface` ring (with the camera badge in the own
/// view) and the Edit button at the bottom end.
class _AvatarRow extends StatelessWidget {
  const _AvatarRow({
    required this.name,
    required this.avatar,
    required this.own,
    required this.uploading,
    required this.progress,
    required this.onAvatarTap,
    required this.editLabel,
    required this.onEdit,
  });

  final String name;
  final ImageProvider? avatar;
  final bool own;
  final bool uploading;
  final double? progress;
  final VoidCallback? onAvatarTap;
  final String? editLabel;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final editLabel = this.editLabel;
    final onAvatarTap = this.onAvatarTap;
    final ring = SizedBox.square(
      dimension: DsSize.profileAvatarRing,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.surface,
          shape: const CircleBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.spacing4),
          child: DsAvatar(
            size: DsAvatarSize.extraLarge,
            image: avatar,
            name: name,
            loading: uploading,
            progress: uploading ? progress : null,
          ),
        ),
      ),
    );
    // The badge sits outside the pressable: its circular shape would clip
    // the badge's corner, which lies beyond the ring.
    final avatarButton = onAvatarTap == null
        ? ring
        : DsPressable(
            onPressed: onAvatarTap,
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
            semanticHint: own
                ? context.l10n.profileChangeAvatar
                : context.l10n.profileViewAvatar,
            child: ring,
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: DsSpacing.spacing8,
      children: [
        Stack(
          children: [
            avatarButton,
            if (own && !uploading)
              const PositionedDirectional(
                end: 0,
                bottom: 0,
                child: IgnorePointer(child: _CameraBadge()),
              ),
          ],
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: editLabel != null
                ? DsButton(
                    label: editLabel,
                    type: DsButtonType.outlined,
                    size: DsButtonSize.small,
                    expand: false,
                    onPressed: onEdit,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// 28 `Primary` circle with a 2 dp `Surface` stroke and the 16 `Camera`
/// glyph in `On Primary`. Decorative: the avatar is the button.
class _CameraBadge extends StatelessWidget {
  const _CameraBadge();

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return SizedBox.square(
      dimension: DsSize.profileCameraBadge,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: scheme.primary,
          shape: CircleBorder(
            side: BorderSide(
              color: scheme.surface,
              width: DsSize.strokeEmphasized,
            ),
          ),
        ),
        child: Center(
          child: DsIcon(
            DsIcons.camera,
            size: DsSize.iconSmall,
            color: scheme.onPrimary,
          ),
        ),
      ),
    );
  }
}
