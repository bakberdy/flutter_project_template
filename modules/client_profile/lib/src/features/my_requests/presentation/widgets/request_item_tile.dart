import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_item.dart';
import 'package:client_profile/src/features/my_requests/presentation/helpers/request_labels.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// One request in the list (BRQ-02 S8 step 2): the type, the subject, the
/// date and the status (`Product/Shared/RequestRow`). Rows go one after
/// another without gaps; the last one has no divider.
class RequestItemTile extends StatelessWidget {
  const RequestItemTile({
    required this.item,
    required this.onTap,
    this.showDivider = true,
    super.key,
  });

  final RequestItem item;
  final VoidCallback onTap;
  final bool showDivider;

  /// The tone of the status label; a status this client does not know is
  /// neutral (S8 step 5).
  RequestStatus get _status => switch (item.status) {
    'under_review' => RequestStatus.underReview,
    'approved' => RequestStatus.approved,
    'rejected' => RequestStatus.rejected,
    'done' => RequestStatus.done,
    _ => RequestStatus.cancelled,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).format(item.createdAt.toLocal());
    final about = l10n.requestReportSummary(
      item.targetType,
      item.categoryLabel,
    );
    return RequestRow(
      type: l10n.requestTypeLabel(item.type),
      subject: item.subjectLabel,
      meta: about == null ? date : '$about · $date',
      status: _status,
      statusLabel: l10n.requestStatusLabel(item.statusDetail),
      showDivider: showDivider,
      onTap: onTap,
    );
  }
}
