import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/widgets/internal/product_fallback_width.dart';
import 'package:shared/src/features/auth/presentation/widgets/common/account_menu_item.dart';

/// `Product/Shared/AccountMenu`: the account shortcuts opened from the
/// avatar of the web header (BRQ-12 S5, S6) or a mobile sheet.
///
/// Content only: a `DsBottomSheet` gives the surface. Column padding 8, gap 4.
///
/// [AccountMenu.signedIn] (`Auth=Signed In`): the identity row (gap
/// 12: `Shared/Avatar` Large from [avatar] or the initials of [name],
/// [name] `title/medium`, [detail] `body/small` `On Surface Variant` — the
/// signed-in user's own phone or e-mail), a divider, the [items] as
/// chevron rows, a divider and the destructive text button [signOutLabel].
///
/// [AccountMenu.signedOut] (`Auth=Signed Out`): [title]
/// (`title/large`), [body] (`body/medium` `On Surface Variant`) and the
/// primary [signInLabel] button; the sign-in screen offers SMS and Apple /
/// Google (decision U2). Every text is the screen's. Without a width bound
/// the menu takes the Figma 320.
class AccountMenu extends StatelessWidget {
  const AccountMenu.signedIn({
    required String this.name,
    required this.items,
    required String this.signOutLabel,
    required VoidCallback this.onSignOut,
    this.detail,
    this.avatar,
    super.key,
  }) : assert(name != '', 'The signed-in menu needs a name'),
       assert(signOutLabel != '', 'Sign-out needs a label'),
       signedIn = true,
       title = null,
       body = null,
       signInLabel = null,
       onSignIn = null;

  const AccountMenu.signedOut({
    required String this.title,
    required String this.signInLabel,
    required VoidCallback this.onSignIn,
    this.body,
    super.key,
  }) : assert(title != '', 'The signed-out menu needs a title'),
       assert(signInLabel != '', 'Sign-in needs a label'),
       signedIn = false,
       name = null,
       detail = null,
       avatar = null,
       items = const [],
       signOutLabel = null,
       onSignOut = null;

  /// Figma `Auth`.
  final bool signedIn;

  /// Figma `Name`.
  final String? name;

  /// Figma `Phone`: the user's own phone or e-mail.
  final String? detail;
  final ImageProvider? avatar;
  final List<AccountMenuItem> items;

  /// «Выйти»; the screen opens LogoutOptions.
  final String? signOutLabel;
  final VoidCallback? onSignOut;

  /// For example «Присоединяйтесь к …».
  final String? title;
  final String? body;

  /// For example «Войти».
  final String? signInLabel;
  final VoidCallback? onSignIn;

  /// Width used where the parent gives none.
  static const double _width = 320;

  @override
  Widget build(BuildContext context) {
    return ProductFallbackWidth(
      width: _width,
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.spacing8),
        child: signedIn ? _SignedIn(menu: this) : _SignedOut(menu: this),
      ),
    );
  }
}

class _SignedIn extends StatelessWidget {
  const _SignedIn({required this.menu});

  final AccountMenu menu;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final name = menu.name ?? '';
    final detail = menu.detail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing4,
      children: [
        MergeSemantics(
          child: Row(
            spacing: DsSpacing.spacing12,
            children: [
              DsAvatar(
                size: DsAvatarSize.large,
                image: menu.avatar,
                name: name,
                excludeFromSemantics: true,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: DsSpacing.spacing4,
                  children: [
                    Text(
                      name,
                      style: text.titleMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    if (detail != null && detail.isNotEmpty)
                      Text(
                        detail,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const DsDivider(),
        for (final item in menu.items)
          DsSettingsRow(
            title: item.label,
            leadingIcon: item.icon,
            badge: switch (item.count) {
              final count? when count > 0 => DsBadge.count(count),
              _ => null,
            },
            onTap: item.onTap,
          ),
        // Without rows, one divider separates the identity from sign-out.
        if (menu.items.isNotEmpty) const DsDivider(),
        DsButton(
          label: menu.signOutLabel ?? '',
          onPressed: menu.onSignOut,
          type: DsButtonType.text,
          tone: DsActionTone.destructive,
        ),
      ],
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut({required this.menu});

  final AccountMenu menu;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final text = context.dsText;
    final body = menu.body;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: DsSpacing.spacing4,
      children: [
        Semantics(
          header: true,
          child: Text(
            menu.title ?? '',
            style: text.titleLarge?.copyWith(color: scheme.onSurface),
          ),
        ),
        if (body != null && body.isNotEmpty)
          Text(
            body,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        DsButton(label: menu.signInLabel ?? '', onPressed: menu.onSignIn),
      ],
    );
  }
}
