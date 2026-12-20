import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/presentation/blocs/data_export/data_export_bloc.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Download my data": request a copy of the
/// personal data, see it prepared, download it while the in-app link is
/// valid (7 days), and ask for a new copy once it expired and 24 h passed.
@RoutePage()
class DataExportScreen extends StatelessWidget implements AutoRouteWrapper {
  const DataExportScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<DataExportBloc>()..add(const DataExportEvent.started()),
    child: this,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<DataExportBloc, DataExportState>(
      listenWhen: (previous, current) =>
          previous.failureSerial != current.failureSerial,
      listener: (context, state) {
        final failure = state.actionFailure;
        if (failure == null) return;
        DsSnackbar.show(
          context,
          message: failure.messageTextOrDefault(context),
          tone: DsSnackbarTone.error,
        );
      },
      builder: (context, state) => Scaffold(
        appBar: DsAppBar(title: l10n.dataExportTitle),
        bottomNavigationBar: state.loadStatus.isSuccess
            ? _ExportAction(state: state)
            : null,
        body: SafeArea(
          child: state.loadStatus.isSuccess
              ? _ExportBody(state: state)
              : _LoadState(
                  failure: switch (state.loadStatus) {
                    ErrorStateStatus(:final failure) => failure,
                    _ => null,
                  },
                  retrying: state.retryButton.isLoading,
                ),
        ),
      ),
    );
  }
}

class _LoadState extends StatelessWidget {
  const _LoadState({this.failure, this.retrying = false});

  final Failure? failure;

  /// A retry runs: the failure stays on screen and Retry shows its loading
  /// state.
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    if (failure == null) {
      return DsAnswerPage(
        status: DsAnswerPageStatus.loading,
        title: l10n.dataExportLoadingTitle,
        description: l10n.ownProfileLoadingDescription,
      );
    }
    final offline = failure is NoConnectionFailure;
    return DsAnswerPage(
      status: offline ? DsAnswerPageStatus.offline : DsAnswerPageStatus.error,
      illustration: offline
          ? StatusIllustration.offline
          : StatusIllustration.error,
      title: offline ? l10n.sessionsOfflineTitle : l10n.dataExportErrorTitle,
      description: failure.messageTextOrDefault(context),
      primaryActionLabel: l10n.sessionsRetry,
      onPrimaryAction: () => context.read<DataExportBloc>().add(
        const DataExportEvent.retried(),
      ),
      primaryActionLoading: retrying,
    );
  }
}

class _ExportBody extends StatelessWidget {
  const _ExportBody({required this.state});

  final DataExportState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.dsText;
    final scheme = context.dsColors;
    final export = state.export;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String when(DateTime value) =>
        DateFormat.yMMMd(locale).add_jm().format(value.toLocal());
    final lines = <String>[
      l10n.dataExportIntro,
      if (export != null)
        switch (export.status) {
          DataExportStatus.preparing => l10n.dataExportPreparing(
            when(export.requestedAt),
            DateFormat.yMMMd(locale).format(export.dueOn),
          ),
          DataExportStatus.ready => l10n.dataExportReady(
            when(export.linkExpiresAt ?? export.dueOn),
          ),
          DataExportStatus.expired => l10n.dataExportExpired,
        },
      if (export != null &&
          export.status == DataExportStatus.expired &&
          !export.canRequestAgain(clock.now()))
        l10n.dataExportNextRequest(when(export.nextRequestAvailableAt)),
    ];
    return ListView(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpacing.spacing12),
            child: Text(
              line,
              style: text.bodyLarge?.copyWith(color: scheme.onSurface),
            ),
          ),
        const SizedBox(height: DsSpacing.spacing8),
        DsListGroup(
          header: l10n.dataExportContentsHeader,
          footer: l10n.dataExportContentsFooter,
          children: [
            DsSettingsRow(
              title: l10n.dataExportContentProfile,
              accessory: DsSettingsAccessory.none,
            ),
          ],
        ),
      ],
    );
  }
}

/// The sticky action of the current state.
class _ExportAction extends StatelessWidget {
  const _ExportAction({required this.state});

  final DataExportState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<DataExportBloc>();
    final export = state.export;
    final request = state.requestButton.isEnabled
        ? () => bloc.add(const DataExportEvent.requested())
        : null;
    final action = export == null
        ? DsBottomAction(
            label: l10n.dataExportRequest,
            loading: state.requestButton.isLoading,
            onPressed: request,
          )
        : switch (export.status) {
            DataExportStatus.preparing => DsBottomAction(
              label: l10n.dataExportRefresh,
              loading: state.refreshButton.isLoading,
              onPressed: state.refreshButton.isEnabled
                  ? () => bloc.add(const DataExportEvent.refreshed())
                  : null,
            ),
            DataExportStatus.ready => DsBottomAction(
              label: l10n.dataExportDownload,
              loading: state.downloadButton.isLoading,
              onPressed: state.downloadButton.isEnabled
                  ? () => bloc.add(const DataExportEvent.downloadRequested())
                  : null,
            ),
            DataExportStatus.expired => DsBottomAction(
              label: l10n.dataExportRequestNew,
              loading: state.requestButton.isLoading,
              onPressed: export.canRequestAgain(clock.now()) ? request : null,
            ),
          };
    return DsBottomActionBar(primary: action);
  }
}
