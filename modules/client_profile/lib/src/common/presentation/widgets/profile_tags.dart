import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A titled group of read-only tags: the interests or the languages of a
/// profile, own or someone else's.
class ProfileTags extends StatelessWidget {
  const ProfileTags({required this.title, required this.tags, super.key});

  final String title;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: DsSpacing.spacing8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.dsText.titleMedium?.copyWith(
              color: context.dsColors.onSurface,
            ),
          ),
        ),
        Wrap(
          spacing: DsSpacing.spacing8,
          runSpacing: DsSpacing.spacing8,
          children: [for (final tag in tags) DsStatusLabel(label: tag)],
        ),
      ],
    );
  }
}
