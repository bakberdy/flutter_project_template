import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/branding/brand_wordmark.dart';
import 'package:shared/src/features/shell/presentation/widgets/common/footer_link.dart';

/// The content both footers share: on `Surface` (full width) with
/// [padding] on every side and gap 16, the content held to
/// [maxContentWidth] and centred: a row (gap 16) of the wordmark
/// (`headline/medium`) and the [tagline] (`title/large`, filling,
/// wrapping), then the [links] as `Shared/Link`s, each after the first
/// kept together with its «·» separator, and the [copyright]
/// (`body/small`, `On Surface Variant`). An empty tagline or copyright is
/// hidden like null. The wordmark takes at most half the row and
/// ellipsizes rather than overflows at large text. Without a width bound
/// it takes [referenceWidth]. Screen readers get a `contentInfo` region.
class FooterContent extends StatelessWidget {
  const FooterContent({
    required this.padding,
    required this.referenceWidth,
    required this.maxContentWidth,
    required this.tagline,
    required this.links,
    required this.copyright,
    super.key,
  });

  final double padding;
  final double referenceWidth;
  final double maxContentWidth;
  final String? tagline;
  final List<FooterLink> links;
  final String? copyright;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    final tagline = this.tagline;
    final copyright = this.copyright;
    final small = context.dsText.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(
          constraints.hasBoundedWidth ? constraints.maxWidth : referenceWidth,
          maxContentWidth,
        );
        final row = math.max(0, width - 2 * padding);
        return SizedBox(
          width: constraints.hasBoundedWidth ? null : referenceWidth,
          child: Semantics(
            role: SemanticsRole.contentInfo,
            container: true,
            explicitChildNodes: true,
            child: ColoredBox(
              color: scheme.surface,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Padding(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: DsSpacing.spacing16,
                      children: [
                        Row(
                          spacing: DsSpacing.spacing16,
                          children: [
                            // At most half the row: ellipsizes rather than
                            // overflows at large text.
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: row / 2),
                              child: Text(
                                brandWordmark,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.dsText.headlineMedium?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            if (tagline != null && tagline.isNotEmpty)
                              Expanded(
                                child: Text(
                                  tagline,
                                  style: context.dsText.titleLarge?.copyWith(
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (links.isNotEmpty)
                          _FooterLinks(links: links, style: small),
                        if (copyright != null && copyright.isNotEmpty)
                          Text(copyright, style: small),
                      ],
                    ),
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

/// The links in reading order, wrapping to new lines; every link after
/// the first is one unbreakable piece with the «·» before it, so a
/// separator never ends a line.
class _FooterLinks extends StatelessWidget {
  const _FooterLinks({required this.links, required this.style});

  /// A typographic separator, the same in every language.
  static const String _separator = '·'; // hardcoded-ui-text: allow

  final List<FooterLink> links;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: DsSpacing.spacing8,
    runSpacing: DsSpacing.spacing4,
    children: [
      for (final (index, link) in links.indexed)
        if (index == 0)
          DsLink(label: link.label, onPressed: link.onPressed)
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: DsSpacing.spacing8,
            children: [
              ExcludeSemantics(child: Text(_separator, style: style)),
              Flexible(
                child: DsLink(label: link.label, onPressed: link.onPressed),
              ),
            ],
          ),
    ],
  );
}
