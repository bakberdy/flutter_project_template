import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/shell/presentation/widgets/common/footer_link.dart';
import 'package:shared/src/features/shell/presentation/widgets/common/internal/footer_content.dart';

/// `Product/Mobile/Footer`: the footer of the mobile public web (below
/// 1024 wide); in the app the rules and support links live in Profile.
///
/// On `Surface`, padding 16, gap 16: the wordmark
/// (`headline/medium`) with the [tagline] (`title/large`, filling the
/// row and wrapping), then the [links] as `Shared/Link`s separated by «·»
/// (wrapping to new lines; the separators are hidden from screen readers)
/// and the [copyright] in `body/small` `On Surface Variant`. The links
/// include the legal documents (BRQ-14 S2 step 4); every text comes from
/// the caller; an empty tagline or copyright is hidden. The content
/// fills the width (the mobile web is below 1024).
/// Without a width bound it takes the Figma width. Screen
/// readers get a `contentInfo` region.
class MobileFooter extends StatelessWidget {
  const MobileFooter({
    this.tagline,
    this.links = const [],
    this.copyright,
    super.key,
  });

  /// Figma «Less scrolling. More living.»; null hides it.
  final String? tagline;

  /// Figma «О проекте · Правила сообщества · Поддержка».
  final List<FooterLink> links;

  /// Figma «© 2026 … · Алматы»; null hides it.
  final String? copyright;

  @override
  Widget build(BuildContext context) => FooterContent(
    padding: DsSpacing.spacing16,
    maxContentWidth: double.infinity,
    referenceWidth: DsSize.referenceWidthMobile,
    tagline: tagline,
    links: links,
    copyright: copyright,
  );
}
