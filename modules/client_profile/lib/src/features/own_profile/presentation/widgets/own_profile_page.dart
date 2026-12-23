import 'package:client_profile/src/features/own_profile/presentation/blocs/own_profile/own_profile_bloc.dart';
import 'package:client_profile/src/features/own_profile/presentation/widgets/own_profile_view.dart';
import 'package:client_profile/src/features/profile_photos/presentation/profile_photos_presentation.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// A scrolling page that starts with the signed-in user's own profile and its
/// photo actions, followed by [slivers]. Pull to refresh loads the profile
/// again. Creates its own [OwnProfileBloc].
class OwnProfilePage extends StatelessWidget {
  const OwnProfilePage({
    required this.controller,
    this.revision = 0,
    this.slivers = const [],
    super.key,
  });

  /// The scroll controller of the page.
  final ScrollController controller;

  /// The profile loads again when this number changes.
  final int revision;

  /// What follows the profile.
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<OwnProfileBloc>()..add(const OwnProfileEvent.started()),
    child: _ReloadOnRevision(
      revision: revision,
      builder: (context) => DsRefreshIndicator(
        onRefresh: () => OwnProfileView.refresh(context),
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            controller: controller,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ProfilePhotosHost(
                  onChanged: () => context.read<OwnProfileBloc>().add(
                    const OwnProfileEvent.retried(),
                  ),
                  hasPhoto: () =>
                      context.read<OwnProfileBloc>().state.profile?.avatarUrl !=
                      null,
                  builder: (context, photos) => OwnProfileView(photos: photos),
                ),
              ),
              ...slivers,
            ],
          ),
        ),
      ),
    ),
  );
}

class _ReloadOnRevision extends StatefulWidget {
  const _ReloadOnRevision({required this.revision, required this.builder});

  final int revision;
  final WidgetBuilder builder;

  @override
  State<_ReloadOnRevision> createState() => _ReloadOnRevisionState();
}

class _ReloadOnRevisionState extends State<_ReloadOnRevision> {
  @override
  void didUpdateWidget(_ReloadOnRevision oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision == widget.revision) return;
    context.read<OwnProfileBloc>().add(const OwnProfileEvent.retried());
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
