import 'package:client_profile/src/features/profile_editor/presentation/blocs/profile_editor/profile_editor_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Keeps the profile editor's Bloc for the pages of the Profile tab
/// ([child]), so a save goes on when the person leaves the editor before it
/// ends.
class ProfileEditorHost extends StatelessWidget {
  const ProfileEditorHost({required this.child, super.key});

  final Widget child;

  /// How many saves went through. A page that shows the profile loads it
  /// again when the number grows.
  static int savesOf(BuildContext context) =>
      context.select<ProfileEditorBloc, int>((bloc) => bloc.state.saves);

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => context.di<ProfileEditorBloc>(),
    child: child,
  );
}
