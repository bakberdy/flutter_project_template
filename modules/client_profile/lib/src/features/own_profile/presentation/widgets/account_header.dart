import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The top of the account page: the avatar, the name, the phone number and the
/// button that changes the photo.
class AccountHeader extends StatelessWidget {
  const AccountHeader({
    required this.name,
    this.avatar,
    this.phoneNumber,
    this.changeButton = ButtonStatus.enabled,
    this.uploadProgress,
    this.onChangePhoto,
    super.key,
  });

  final String name;
  final ImageProvider? avatar;
  final String? phoneNumber;

  /// The change button; while it loads (the photo uploads) it tells screen
  /// readers the progress.
  final ButtonStatus changeButton;

  /// Share (0..1) of the bytes sent, null before the first byte.
  final double? uploadProgress;

  /// Opens the photo actions; null leaves the button disabled.
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    final number = phoneNumber;
    final phone = number == null ? null : DsCountry.formatE164(number);
    final progress = uploadProgress;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.spacing16,
        vertical: DsSpacing.spacing24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing8,
        children: [
          DsAvatar(
            size: DsAvatarSize.extraLarge,
            image: avatar,
            name: name,
          ),
          Semantics(
            header: true,
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(color: scheme.onSurface),
            ),
          ),
          if (phone != null)
            Text(
              phone,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          DsButton(
            label: l10n.photoChange,
            type: DsButtonType.outlined,
            size: DsButtonSize.small,
            expand: false,
            loading: changeButton.isLoading,
            semanticLabel: changeButton.isLoading && progress != null
                ? l10n.photoUploading((progress * 100).round())
                : null,
            onPressed: changeButton.isEnabled ? onChangePhoto : null,
          ),
        ],
      ),
    );
  }
}
