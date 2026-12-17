import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/features/shell/presentation/widgets/common/footer_link.dart';
import 'package:shared/src/features/shell/presentation/widgets/common/internal/footer_content.dart';

/// `Product/Desktop/Footer`: the footer of the public web pages from 1024
/// wide (landing, rules, about); not used in the app or the admin.
///
/// On `Surface`, padding 32, gap 16: the wordmark
/// (`headline/medium`) with the [tagline] (`title/large`, filling the
/// row and wrapping), then the [links] as `Shared/Link`s separated by «·»
/// (wrapping to new lines; the separators are hidden from screen readers)
/// and the [copyright] in `body/small` `On Surface Variant`. The links
/// include the legal documents (BRQ-14 S2 step 4); every text comes from
/// the caller; an empty tagline or copyright is hidden. The content is
/// held to the 1280 web container and centred; the `Surface` fills the
/// whole width.
/// Without a width bound it takes the Figma width. Screen
/// readers get a `contentInfo` region.
class DesktopFooter extends StatelessWidget {
  const DesktopFooter({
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
    padding: DsSpacing.spacing32,
    maxContentWidth: DsSize.referenceWidthWeb,
    referenceWidth: DsSize.referenceWidthWeb,
    tagline: tagline,
    links: links,
    copyright: copyright,
  );
}
