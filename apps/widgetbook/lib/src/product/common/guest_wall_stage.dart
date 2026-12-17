import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Hosts a `GuestWall` in the catalogue: the pending intent goes nowhere and
/// the sign-in path opens nothing, so tapping a button starts no flow.
class GuestWallStage extends StatelessWidget {
  const GuestWallStage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RepositoryProvider<PendingIntentWriter>.value(
        value: const _DiscardingWriter(),
        child: StackRouterScope(
          controller: _InertRouter(),
          stateHash: 0,
          child: child,
        ),
      );
}

class _DiscardingWriter implements PendingIntentWriter {
  const _DiscardingWriter();

  @override
  Future<void> write(PendingIntent intent) async {}
}

/// A router that opens no path: `startSignIn` only calls `pushPath`.
class _InertRouter implements StackRouter {
  @override
  Future<T?> pushPath<T extends Object?>(
    String path, {
    bool includePrefixMatches = false,
    OnNavigationFailure? onFailure,
  }) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
