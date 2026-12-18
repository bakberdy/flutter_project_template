// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_preferences_router.dart';

/// generated route for
/// [LegalDocumentScreen]
class LegalDocumentRoute extends PageRouteInfo<LegalDocumentRouteArgs> {
  LegalDocumentRoute({
    required String code,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         LegalDocumentRoute.name,
         args: LegalDocumentRouteArgs(code: code, key: key),
         rawPathParams: {'code': code},
         initialChildren: children,
       );

  static const String name = 'LegalDocumentRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<LegalDocumentRouteArgs>(
        orElse: () =>
            LegalDocumentRouteArgs(code: pathParams.getString('code')),
      );
      return WrappedRoute(
        child: LegalDocumentScreen(code: args.code, key: args.key),
      );
    },
  );
}

class LegalDocumentRouteArgs {
  const LegalDocumentRouteArgs({required this.code, this.key});

  final String code;

  final Key? key;

  @override
  String toString() {
    return 'LegalDocumentRouteArgs{code: $code, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LegalDocumentRouteArgs) return false;
    return code == other.code && key == other.key;
  }

  @override
  int get hashCode => code.hashCode ^ key.hashCode;
}

/// generated route for
/// [LegalDocumentsScreen]
class LegalDocumentsRoute extends PageRouteInfo<void> {
  const LegalDocumentsRoute({List<PageRouteInfo>? children})
    : super(LegalDocumentsRoute.name, initialChildren: children);

  static const String name = 'LegalDocumentsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const LegalDocumentsScreen());
    },
  );
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
    : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SettingsScreen());
    },
  );
}

/// generated route for
/// [UserPreferencesAppearanceScreen]
class UserPreferencesAppearanceRoute extends PageRouteInfo<void> {
  const UserPreferencesAppearanceRoute({List<PageRouteInfo>? children})
    : super(UserPreferencesAppearanceRoute.name, initialChildren: children);

  static const String name = 'UserPreferencesAppearanceRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const UserPreferencesAppearanceScreen();
    },
  );
}

/// generated route for
/// [UserPreferencesLocaleScreen]
class UserPreferencesLocaleRoute extends PageRouteInfo<void> {
  const UserPreferencesLocaleRoute({List<PageRouteInfo>? children})
    : super(UserPreferencesLocaleRoute.name, initialChildren: children);

  static const String name = 'UserPreferencesLocaleRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const UserPreferencesLocaleScreen();
    },
  );
}
