// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_profile_router.dart';

/// generated route for
/// [AccountDeletionScreen]
class AccountDeletionRoute extends PageRouteInfo<AccountDeletionRouteArgs> {
  AccountDeletionRoute({
    DateTime? dueOn,
    bool isDeleted = false,
    bool signedIn = true,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AccountDeletionRoute.name,
         args: AccountDeletionRouteArgs(
           dueOn: dueOn,
           isDeleted: isDeleted,
           signedIn: signedIn,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'AccountDeletionRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AccountDeletionRouteArgs>(
        orElse: () => const AccountDeletionRouteArgs(),
      );
      return AccountDeletionScreen(
        dueOn: args.dueOn,
        isDeleted: args.isDeleted,
        signedIn: args.signedIn,
        key: args.key,
      );
    },
  );
}

class AccountDeletionRouteArgs {
  const AccountDeletionRouteArgs({
    this.dueOn,
    this.isDeleted = false,
    this.signedIn = true,
    this.key,
  });

  final DateTime? dueOn;

  final bool isDeleted;

  final bool signedIn;

  final Key? key;

  @override
  String toString() {
    return 'AccountDeletionRouteArgs{dueOn: $dueOn, isDeleted: $isDeleted, signedIn: $signedIn, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AccountDeletionRouteArgs) return false;
    return dueOn == other.dueOn &&
        isDeleted == other.isDeleted &&
        signedIn == other.signedIn &&
        key == other.key;
  }

  @override
  int get hashCode =>
      dueOn.hashCode ^ isDeleted.hashCode ^ signedIn.hashCode ^ key.hashCode;
}

/// generated route for
/// [AccountRestrictedScreen]
class AccountRestrictedRoute extends PageRouteInfo<AccountRestrictedRouteArgs> {
  AccountRestrictedRoute({
    required AccountRestriction restriction,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AccountRestrictedRoute.name,
         args: AccountRestrictedRouteArgs(restriction: restriction, key: key),
         initialChildren: children,
       );

  static const String name = 'AccountRestrictedRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AccountRestrictedRouteArgs>();
      return AccountRestrictedScreen(
        restriction: args.restriction,
        key: args.key,
      );
    },
  );
}

class AccountRestrictedRouteArgs {
  const AccountRestrictedRouteArgs({required this.restriction, this.key});

  final AccountRestriction restriction;

  final Key? key;

  @override
  String toString() {
    return 'AccountRestrictedRouteArgs{restriction: $restriction, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AccountRestrictedRouteArgs) return false;
    return restriction == other.restriction && key == other.key;
  }

  @override
  int get hashCode => restriction.hashCode ^ key.hashCode;
}

/// generated route for
/// [DataExportScreen]
class DataExportRoute extends PageRouteInfo<void> {
  const DataExportRoute({List<PageRouteInfo>? children})
    : super(DataExportRoute.name, initialChildren: children);

  static const String name = 'DataExportRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const DataExportScreen());
    },
  );
}

/// generated route for
/// [DeleteAccountScreen]
class DeleteAccountRoute extends PageRouteInfo<DeleteAccountRouteArgs> {
  DeleteAccountRoute({String? reason, Key? key, List<PageRouteInfo>? children})
    : super(
        DeleteAccountRoute.name,
        args: DeleteAccountRouteArgs(reason: reason, key: key),
        rawQueryParams: {'reason': reason},
        initialChildren: children,
      );

  static const String name = 'DeleteAccountRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<DeleteAccountRouteArgs>(
        orElse: () =>
            DeleteAccountRouteArgs(reason: queryParams.optString('reason')),
      );
      return WrappedRoute(
        child: DeleteAccountScreen(reason: args.reason, key: args.key),
      );
    },
  );
}

class DeleteAccountRouteArgs {
  const DeleteAccountRouteArgs({this.reason, this.key});

  final String? reason;

  final Key? key;

  @override
  String toString() {
    return 'DeleteAccountRouteArgs{reason: $reason, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DeleteAccountRouteArgs) return false;
    return reason == other.reason && key == other.key;
  }

  @override
  int get hashCode => reason.hashCode ^ key.hashCode;
}

/// generated route for
/// [DeletionNoticeScreen]
class DeletionNoticeRoute extends PageRouteInfo<DeletionNoticeRouteArgs> {
  DeletionNoticeRoute({String? dueOn, Key? key, List<PageRouteInfo>? children})
    : super(
        DeletionNoticeRoute.name,
        args: DeletionNoticeRouteArgs(dueOn: dueOn, key: key),
        rawQueryParams: {'dueOn': dueOn},
        initialChildren: children,
      );

  static const String name = 'DeletionNoticeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final queryParams = data.queryParams;
      final args = data.argsAs<DeletionNoticeRouteArgs>(
        orElse: () =>
            DeletionNoticeRouteArgs(dueOn: queryParams.optString('dueOn')),
      );
      return DeletionNoticeScreen(dueOn: args.dueOn, key: args.key);
    },
  );
}

class DeletionNoticeRouteArgs {
  const DeletionNoticeRouteArgs({this.dueOn, this.key});

  final String? dueOn;

  final Key? key;

  @override
  String toString() {
    return 'DeletionNoticeRouteArgs{dueOn: $dueOn, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! DeletionNoticeRouteArgs) return false;
    return dueOn == other.dueOn && key == other.key;
  }

  @override
  int get hashCode => dueOn.hashCode ^ key.hashCode;
}

/// generated route for
/// [PhotoAccessDeniedScreen]
class PhotoAccessDeniedRoute extends PageRouteInfo<void> {
  const PhotoAccessDeniedRoute({List<PageRouteInfo>? children})
    : super(PhotoAccessDeniedRoute.name, initialChildren: children);

  static const String name = 'PhotoAccessDeniedRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PhotoAccessDeniedScreen();
    },
  );
}

/// generated route for
/// [ProfileEditorScreen]
class ProfileEditorRoute extends PageRouteInfo<void> {
  const ProfileEditorRoute({List<PageRouteInfo>? children})
    : super(ProfileEditorRoute.name, initialChildren: children);

  static const String name = 'ProfileEditorRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const ProfileEditorScreen());
    },
  );
}

/// generated route for
/// [ProfileTabScreen]
class ProfileTabRoute extends PageRouteInfo<void> {
  const ProfileTabRoute({List<PageRouteInfo>? children})
    : super(ProfileTabRoute.name, initialChildren: children);

  static const String name = 'ProfileTabRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfileTabScreen();
    },
  );
}

/// generated route for
/// [SessionsScreen]
class SessionsRoute extends PageRouteInfo<void> {
  const SessionsRoute({List<PageRouteInfo>? children})
    : super(SessionsRoute.name, initialChildren: children);

  static const String name = 'SessionsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SessionsScreen());
    },
  );
}

/// generated route for
/// [UserProfileScreen]
class UserProfileRoute extends PageRouteInfo<void> {
  const UserProfileRoute({List<PageRouteInfo>? children})
    : super(UserProfileRoute.name, initialChildren: children);

  static const String name = 'UserProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const UserProfileScreen());
    },
  );
}
