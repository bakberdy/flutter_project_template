import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/features/account_status/presentation/screens/account_deletion_screen.dart';
import 'package:flutter/widgets.dart';

/// The deletion notice a guest meets when a sign-in is refused, or a session
/// is ended, for a pending deletion (BRQ-01 A19). It opens by
/// `ClientProfilePaths.deletionNotice` above whatever the guest sees.
///
/// [dueOn] is the primitive `dueOn` query value, an ISO 8601 date. A missing
/// or unreadable value shows no date.
@RoutePage()
class DeletionNoticeScreen extends StatelessWidget {
  const DeletionNoticeScreen({@queryParam this.dueOn, super.key});

  final String? dueOn;

  @override
  Widget build(BuildContext context) => AccountDeletionScreen(
    dueOn: DateTime.tryParse(dueOn ?? ''),
    signedIn: false,
  );
}
