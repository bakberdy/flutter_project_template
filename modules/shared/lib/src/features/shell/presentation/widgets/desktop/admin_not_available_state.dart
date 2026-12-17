import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/localization/shared_localization_context_x.dart';
import 'package:shared/src/common/presentation/illustrations/status_illustration.dart';

/// The Web Admin state "Not available for your role": shown in place of a
/// section the staff role cannot open and by any screen whose operation
/// returns `403 FORBIDDEN` (BRQ-13 R11; NFR-02). A normal state, not an
/// error page, and it never carries data.
///
/// Composed from `Shared/StateView` (`Type=No permission`); the texts are
/// the shared ones, so every module shows the same words.
class AdminNotAvailableState extends StatelessWidget {
  const AdminNotAvailableState({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: DsStateView(
      illustration: StatusIllustration.locationOff,
      title: context.l10n.adminNotAvailableTitle,
      description: context.l10n.adminNotAvailableDescription,
    ),
  );
}
