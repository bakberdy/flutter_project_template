import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class AppVersionView extends StatelessWidget {
  const AppVersionView({
    super.key,
    this.version,
    this.buildNumber,
    this.appName,
    this.packageName,
    this.showBuildDetails = false,
  });

  final String? version;
  final String? buildNumber;
  final String? appName;
  final String? packageName;
  final bool showBuildDetails;

  @override
  Widget build(BuildContext context) {
    final textStyle = context.dsText.bodyMedium;
    final version = this.version;
    final buildNumber = this.buildNumber;
    final appName = this.appName;
    final packageName = this.packageName;
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Column(
        children: [
          const Spacer(),
          const SizedBox(height: DsSpacing.spacing24),
          if (version != null && buildNumber != null)
            SelectableText(
              context.l10n.appVersionWithBuild(version, buildNumber),
              style: textStyle,
            ),
          if (showBuildDetails) ...[
            const SizedBox(height: DsSpacing.spacing12),
            if (appName != null)
              SelectableText(
                context.l10n.appNameValue(appName),
                style: textStyle,
              ),
            if (packageName != null)
              SelectableText(
                context.l10n.appPackageNameValue(packageName),
                style: textStyle,
              ),
            if (buildNumber != null)
              SelectableText(
                context.l10n.appBuildNumberValue(buildNumber),
                style: textStyle,
              ),
          ],
          // The page runs under the floating main navigation: the text stays
          // above the bar.
          SizedBox(
            height: DsSpacing.spacing16 + MediaQuery.paddingOf(context).bottom,
          ),
        ],
      ),
    );
  }
}
