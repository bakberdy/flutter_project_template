import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/illustrations/status_illustration.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';

/// One thing an account unlocks, with the glyph that stands for it.
typedef WallBenefit = ({DsIcons icon, String label});

/// `Product/Shared/RegistrationWall`: the full-screen "Register first"
/// state a guest sees on a profile or on the My events, Notifications and
/// Profile tabs (BRQ-01 S11, R17, R18).
///
/// Centred column gap 24: the `Celebrate` illustration (240), [title]
/// (`headline/small`, a header) and [description] (`body/large`, `On
/// Surface Variant`) centred, the [benefits] as static rows (what an
/// account unlocks; no data of the protected place, R17), the primary
/// [registerLabel] and text [signInLabel] buttons, and the optional
/// [documentsLabel] link (BRQ-14 AC5). The Figma `Context` (Profile, My
/// profile, MyEvents, Notifications) is the screen's copy; Back and the
/// main navigation are the screen's (decision W1). Without a width bound
/// it takes the Figma 408.
class RegistrationWall extends StatelessWidget {
  const RegistrationWall({
    required this.title,
    required this.registerLabel,
    required this.onRegister,
    required this.signInLabel,
    required this.onSignIn,
    this.description,
    this.benefits = const [],
    this.documentsLabel,
    this.onDocuments,
    super.key,
  });

  /// For example «Зарегистрируйтесь, чтобы открыть профиль».
  final String title;
  final String? description;

  /// What an account unlocks; blank entries are skipped and an empty list
  /// hides the list.
  final List<WallBenefit> benefits;

  /// «Зарегистрироваться».
  final String registerLabel;
  final VoidCallback onRegister;

  /// «Уже есть аккаунт? Войти».
  final String signInLabel;
  final VoidCallback onSignIn;

  /// «Документы и правила»; hidden without [onDocuments].
  final String? documentsLabel;
  final VoidCallback? onDocuments;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final description = this.description;
    final documentsLabel = this.documentsLabel;
    final onDocuments = this.onDocuments;
    // Empty benefit texts are skipped.
    final benefits = [
      for (final benefit in this.benefits)
        if (benefit.label.trim().isNotEmpty) benefit,
    ];
    return ProductFallbackWidth(
      width: DsSize.productListWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: DsSpacing.spacing24,
        children: [
          const Center(child: DsIllustration(StatusIllustration.celebrate)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(color: scheme.onSurface),
                ),
              ),
              if (description != null && description.isNotEmpty)
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          if (benefits.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final benefit in benefits)
                  DsSettingsRow(
                    title: benefit.label,
                    leadingIcon: benefit.icon,
                    accessory: DsSettingsAccessory.none,
                  ),
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing8,
            children: [
              DsButton(label: registerLabel, onPressed: onRegister),
              DsButton(
                label: signInLabel,
                onPressed: onSignIn,
                type: DsButtonType.text,
              ),
            ],
          ),
          if (documentsLabel != null &&
              documentsLabel.isNotEmpty &&
              onDocuments != null)
            Center(
              child: DsLink(label: documentsLabel, onPressed: onDocuments),
            ),
        ],
      ),
    );
  }
}
