import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/branding/brand_wordmark.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';

/// `Product/Desktop/Header`: the main navigation of the web from 1024 wide
/// (BRQ-12 S5: Feed · My events · ⊕ · Notifications · Profile · language;
/// a guest sees «Войти» instead of Profile).
///
/// On `Surface` (full width), the content held to the 1280 web container
/// and centred in it, padding 32, one row (gap 16, centred): the wordmark
/// (`headline/medium`, at most half the row, ellipsized at large
/// text), then a bar with the navigation at the start and, at the end,
/// the language button (`Shared/Button/Text` with `Expand More`) and
/// «Войти» (`Shared/Button/Outlined`, Figma `Show Sign In`). The
/// navigation holds the [destinations] as `DsNavigationTab`s (Figma
/// `Shared/Tabs` Primary items; their icons are not shown) and, with
/// [createLabel] and [onCreate] (Figma `Show Create Action`), the ⊕
/// `Shared/Button/Primary` after the first half of the destinations
/// (rounded up), 16 from its neighbours. When the bar does not fit
/// (narrow window, large text) it scrolls horizontally as a whole, with a
/// scrollbar on pointer devices; the vertical mouse wheel scrolls it and
/// a focused item is scrolled into view. Without a width bound the header
/// takes the Figma 1280.
///
/// Tapping a destination calls [onSelected] with its index, also for the
/// selected one; [selectedIndex] null marks nothing. The caller decides
/// what a guest sees. For a guest BRQ-12 S5 step 1 keeps Feed, ⊕, My
/// events and Notifications and shows «Войти» instead of Profile; My
/// events and Notifications open the registration wall (BRQ-12 A14,
/// BRQ-01 R18, AC21) and ⊕ opens web sign-in first (BRQ-12 A13, BRQ-01
/// R18). So a guest caller leaves Profile out and gives [signInLabel] /
/// [onSignIn]. The language button shows [languageLabel] (the current
/// language, for example «RU»), is announced by the full name of the
/// selected item of [languages] with the hint «Выбрать язык», and opens
/// a Selection `DsMenu` of [languages] titled «Язык»; exactly one
/// language is `selected`.
///
/// Screen readers get a navigation group named «Основная навигация» with
/// the destinations as links with the selected state (not a tab bar; the
/// Flutter web engine maps it to `aria-current`, not verified in a
/// browser) and ⊕ as a button; a badge's meaning joins its destination's
/// label; the wordmark is a header. The header itself is no landmark:
/// Flutter's `SemanticsRole` has no banner role. ← / → move focus inside
/// the navigation (the way the arrow points), Tab visits each item.
class DesktopHeader extends StatelessWidget {
  const DesktopHeader({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.createLabel,
    this.onCreate,
    this.languageLabel,
    this.languages = const [],
    this.signInLabel,
    this.onSignIn,
    super.key,
  }) : assert(
         destinations.length >= 1 && destinations.length <= 4,
         'The header has 1 to 4 destinations',
       ),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < destinations.length),
         'selectedIndex must point to a destination',
       ),
       assert(
         (createLabel == null) == (onCreate == null),
         'The create action needs both its label and its callback',
       ),
       assert(
         (languageLabel == null) == (languages.length < 1),
         'The language button needs its label and the languages',
       ),
       assert(
         (signInLabel == null) == (onSignIn == null),
         'Sign in needs both its label and its callback',
       );

  /// Figma items «Лента», «Мои встречи», «Уведомления», «Профиль».
  final List<DsNavigationDestination> destinations;

  /// Figma `Active`; null marks nothing.
  final int? selectedIndex;

  final ValueChanged<int> onSelected;

  /// Label of ⊕ (Figma «Создать»).
  final String? createLabel;

  /// Opens the "Open in the app" dialog, after web sign-in for a guest
  /// (BRQ-12 A13).
  final VoidCallback? onCreate;

  /// The current language as the button shows it (Figma «RU»); null hides
  /// the button.
  final String? languageLabel;

  /// The choices of the language menu, the current one `selected`.
  final List<DsMenuItem> languages;

  /// Figma «Войти» (`Show Sign In`), for a guest.
  final String? signInLabel;

  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    assert(
      languages.isEmpty ||
          languages.where((language) => language.selected).length == 1,
      'Exactly one language is selected',
    );
    final scheme = context.dsColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? math.min(constraints.maxWidth, DsSize.referenceWidthWeb)
            : DsSize.referenceWidthWeb;
        final row = math.max(0, width - 2 * DsSpacing.spacing32);
        return SizedBox(
          width: constraints.hasBoundedWidth ? null : DsSize.referenceWidthWeb,
          child: ColoredBox(
            color: scheme.surface,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: DsSize.referenceWidthWeb,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DsSpacing.spacing32),
                  child: Row(
                    spacing: DsSpacing.spacing16,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: row / 2),
                        child: Semantics(
                          header: true,
                          child: Text(
                            brandWordmark,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.dsText.headlineMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _HeaderBar(
                          navigation: _HeaderNavigation(
                            destinations: destinations,
                            selectedIndex: selectedIndex,
                            onSelected: onSelected,
                            createLabel: createLabel,
                            onCreate: onCreate,
                          ),
                          languageLabel: languageLabel,
                          languages: languages,
                          signInLabel: signInLabel,
                          onSignIn: onSignIn,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The navigation at the start and language / sign in at the end of the
/// available width; one horizontal scroll area when they do not fit, with
/// a scrollbar and the vertical mouse wheel mapped to it.
class _HeaderBar extends StatefulWidget {
  const _HeaderBar({
    required this.navigation,
    required this.languageLabel,
    required this.languages,
    required this.signInLabel,
    required this.onSignIn,
  });

  final Widget navigation;
  final String? languageLabel;
  final List<DsMenuItem> languages;
  final String? signInLabel;
  final VoidCallback? onSignIn;

  @override
  State<_HeaderBar> createState() => _HeaderBarState();
}

class _HeaderBarState extends State<_HeaderBar> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A vertical wheel turn scrolls the bar sideways; horizontal wheels and
  /// trackpads are handled by the scroll view itself.
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_scroll.hasClients) return;
    final delta = event.scrollDelta;
    final position = _scroll.position;
    if (delta.dx != 0 || delta.dy == 0) return;
    if (position.maxScrollExtent <= position.minScrollExtent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      position.jumpTo(
        (position.pixels + delta.dy).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageLabel = widget.languageLabel;
    final signInLabel = widget.signInLabel;
    final onSignIn = widget.onSignIn;
    return LayoutBuilder(
      builder: (context, constraints) => Listener(
        onPointerSignal: _onPointerSignal,
        child: Scrollbar(
          controller: _scroll,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: IntrinsicWidth(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: DsSpacing.spacing16,
                    children: [
                      widget.navigation,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: DsSpacing.spacing16,
                        children: [
                          if (languageLabel != null)
                            _LanguageButton(
                              label: languageLabel,
                              languages: widget.languages,
                            ),
                          if (signInLabel != null && onSignIn != null)
                            DsButton(
                              label: signInLabel,
                              onPressed: onSignIn,
                              type: DsButtonType.outlined,
                              expand: false,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The navigation group: destinations and ⊕ in BRQ-12 S5 order.
class _HeaderNavigation extends StatelessWidget {
  const _HeaderNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.createLabel,
    required this.onCreate,
  });

  final List<DsNavigationDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final String? createLabel;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final createLabel = this.createLabel;
    final onCreate = this.onCreate;
    final items = <Widget>[
      for (final (index, destination) in destinations.indexed)
        DsNavigationTab(
          label: destination.label,
          selected: index == selectedIndex,
          badge: destination.badge,
          onPressed: destination.enabled ? () => onSelected(index) : null,
        ),
    ];
    if (createLabel != null && onCreate != null) {
      items.insert(
        (destinations.length + 1) ~/ 2,
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.spacing16,
          ),
          child: DsButton(
            label: createLabel,
            onPressed: onCreate,
            leadingIcon: DsIcons.add,
            expand: false,
          ),
        ),
      );
    }
    return Semantics(
      role: SemanticsRole.navigation,
      container: true,
      explicitChildNodes: true,
      label: context.l10n.shellMainNavigation,
      child: DsArrowFocusGroup(
        axis: Axis.horizontal,
        child: Row(mainAxisSize: MainAxisSize.min, children: items),
      ),
    );
  }
}

/// Figma `Language`: the current language with `Expand More`, announced
/// by its full name, opening the Selection menu of the languages.
class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.label, required this.languages});

  final String label;
  final List<DsMenuItem> languages;

  @override
  Widget build(BuildContext context) {
    final current = languages.where((language) => language.selected);
    return DsButton(
      label: label,
      type: DsButtonType.text,
      trailingIcon: DsIcons.expandMore,
      semanticLabel: current.isEmpty ? null : current.first.label,
      semanticHint: context.l10n.shellLanguageHint,
      expand: false,
      onPressed: () => DsMenu.show(
        context,
        items: languages,
        title: context.l10n.shellLanguage,
        selection: true,
      ),
    );
  }
}
