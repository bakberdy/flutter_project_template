import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/my_requests/domain/entities/request_group_filter.dart';
import 'package:client_profile/src/features/my_requests/presentation/blocs/my_requests/my_requests_bloc.dart';
import 'package:client_profile/src/features/my_requests/presentation/widgets/request_item_tile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// My requests (BRQ-02 S8, A17, R13): all the user's requests in one place,
/// newest first, with the chips Active and Completed. A request opens its
/// timeline. Empty, offline (the last loaded list with a note) and error
/// (with Retry) states are shown.
@RoutePage()
class MyRequestsScreen extends StatelessWidget implements AutoRouteWrapper {
  const MyRequestsScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<MyRequestsBloc>()..add(const MyRequestsEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: DsAppBar(title: l10n.myRequestsTitle),
      body: SafeArea(
        child: BlocBuilder<MyRequestsBloc, MyRequestsState>(
          builder: (context, state) {
            final bloc = context.read<MyRequestsBloc>();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DsSpacing.spacing16,
                    DsSpacing.spacing24,
                    DsSpacing.spacing16,
                    0,
                  ),
                  child: Text(
                    l10n.myRequestsIntro,
                    style: context.dsText.bodyMedium?.copyWith(
                      color: context.dsColors.onSurfaceVariant,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(DsSpacing.spacing24).copyWith(
                    left: DsSpacing.spacing16,
                    right: DsSpacing.spacing16,
                  ),
                  child: Wrap(
                    spacing: DsSpacing.spacing8,
                    children: [
                      DsFilterChip(
                        label: l10n.requestsChipActive,
                        selected: state.group == RequestGroupFilter.active,
                        onSelected: (_) => bloc.add(
                          const MyRequestsEvent.groupChanged(
                            RequestGroupFilter.active,
                          ),
                        ),
                      ),
                      DsFilterChip(
                        label: l10n.requestsChipCompleted,
                        selected: state.group == RequestGroupFilter.completed,
                        onSelected: (_) => bloc.add(
                          const MyRequestsEvent.groupChanged(
                            RequestGroupFilter.completed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _Body(state: state)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final MyRequestsState state;

  /// Opens a request and reloads the list on return: what was done there
  /// (cancel, an appeal) moves the request between the chips.
  Future<void> _open(BuildContext context, String requestId) async {
    final bloc = context.read<MyRequestsBloc>();
    await context.router.pushPath<Object?>(
      ClientProfilePaths.requestDetailOf(requestId),
    );
    if (!bloc.isClosed) bloc.add(const MyRequestsEvent.started());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<MyRequestsBloc>();
    final items = state.lists[state.group];
    final status = state.status;
    final failure = status is ErrorStateStatus ? status.failure : null;
    if (items == null) {
      // A retry keeps the last failure on screen with Retry loading.
      final shown = failure ?? (status.isLoading ? state.failure : null);
      if (shown == null) {
        return DsAnswerPage(
          status: DsAnswerPageStatus.loading,
          title: l10n.requestsLoadingTitle,
          description: l10n.ownProfileLoadingDescription,
        );
      }
      final offline = shown is NoConnectionFailure;
      return DsAnswerPage(
        status: offline ? DsAnswerPageStatus.offline : DsAnswerPageStatus.error,
        illustration: offline
            ? StatusIllustration.offline
            : StatusIllustration.error,
        title: offline ? l10n.requestsOfflineTitle : l10n.requestsErrorTitle,
        description: shown.messageTextOrDefault(context),
        primaryActionLabel: l10n.sessionsRetry,
        onPrimaryAction: () => bloc.add(const MyRequestsEvent.started()),
        primaryActionLoading: status.isLoading,
      );
    }
    return DsRefreshIndicator(
      onRefresh: () async {
        bloc.add(const MyRequestsEvent.started());
        await bloc.stream.firstWhere((state) => !state.status.isLoading);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (failure != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DsSpacing.spacing16,
                0,
                DsSpacing.spacing16,
                DsSpacing.spacing12,
              ),
              child: Text(
                l10n.requestsOfflineNote,
                style: context.dsText.bodyMedium?.copyWith(
                  color: context.dsColors.onSurfaceVariant,
                ),
              ),
            ),
          if (items.isEmpty)
            SizedBox(
              height: 360,
              child: DsAnswerPage(
                status: DsAnswerPageStatus.empty,
                illustration: StatusIllustration.empty,
                title: state.group == RequestGroupFilter.active
                    ? l10n.requestsEmptyActiveTitle
                    : l10n.requestsEmptyCompletedTitle,
                description: l10n.requestsEmptyDescription,
              ),
            )
          else
            Column(
              children: [
                for (final (index, item) in items.indexed)
                  RequestItemTile(
                    key: ValueKey(item.id),
                    item: item,
                    showDivider: index < items.length - 1,
                    onTap: () => unawaited(_open(context, item.id)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
