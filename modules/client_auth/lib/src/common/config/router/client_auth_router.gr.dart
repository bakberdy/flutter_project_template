// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'client_auth_router.dart';

/// generated route for
/// [AuthCodeScreen]
class AuthCodeRoute extends PageRouteInfo<AuthCodeRouteArgs> {
  AuthCodeRoute({
    required PhoneNumber phone,
    required SmsCodeRequest request,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         AuthCodeRoute.name,
         args: AuthCodeRouteArgs(phone: phone, request: request, key: key),
         initialChildren: children,
       );

  static const String name = 'AuthCodeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AuthCodeRouteArgs>();
      return WrappedRoute(
        child: AuthCodeScreen(
          phone: args.phone,
          request: args.request,
          key: args.key,
        ),
      );
    },
  );
}

class AuthCodeRouteArgs {
  const AuthCodeRouteArgs({
    required this.phone,
    required this.request,
    this.key,
  });

  final PhoneNumber phone;

  final SmsCodeRequest request;

  final Key? key;

  @override
  String toString() {
    return 'AuthCodeRouteArgs{phone: $phone, request: $request, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AuthCodeRouteArgs) return false;
    return phone == other.phone && request == other.request && key == other.key;
  }

  @override
  int get hashCode => phone.hashCode ^ request.hashCode ^ key.hashCode;
}

/// generated route for
/// [AuthPhoneScreen]
class AuthPhoneRoute extends PageRouteInfo<void> {
  const AuthPhoneRoute({List<PageRouteInfo>? children})
    : super(AuthPhoneRoute.name, initialChildren: children);

  static const String name = 'AuthPhoneRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const AuthPhoneScreen());
    },
  );
}

/// generated route for
/// [AuthWrapperScreen]
class AuthWrapperRoute extends PageRouteInfo<void> {
  const AuthWrapperRoute({List<PageRouteInfo>? children})
    : super(AuthWrapperRoute.name, initialChildren: children);

  static const String name = 'AuthWrapperRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AuthWrapperScreen();
    },
  );
}

/// generated route for
/// [PhoneVerificationCodeScreen]
class PhoneVerificationCodeRoute
    extends PageRouteInfo<PhoneVerificationCodeRouteArgs> {
  PhoneVerificationCodeRoute({
    required PhoneNumber phone,
    required SmsCodeRequest request,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PhoneVerificationCodeRoute.name,
         args: PhoneVerificationCodeRouteArgs(
           phone: phone,
           request: request,
           key: key,
         ),
         initialChildren: children,
       );

  static const String name = 'PhoneVerificationCodeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PhoneVerificationCodeRouteArgs>();
      return WrappedRoute(
        child: PhoneVerificationCodeScreen(
          phone: args.phone,
          request: args.request,
          key: args.key,
        ),
      );
    },
  );
}

class PhoneVerificationCodeRouteArgs {
  const PhoneVerificationCodeRouteArgs({
    required this.phone,
    required this.request,
    this.key,
  });

  final PhoneNumber phone;

  final SmsCodeRequest request;

  final Key? key;

  @override
  String toString() {
    return 'PhoneVerificationCodeRouteArgs{phone: $phone, request: $request, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PhoneVerificationCodeRouteArgs) return false;
    return phone == other.phone && request == other.request && key == other.key;
  }

  @override
  int get hashCode => phone.hashCode ^ request.hashCode ^ key.hashCode;
}

/// generated route for
/// [PhoneVerificationLinkScreen]
class PhoneVerificationLinkRoute
    extends PageRouteInfo<PhoneVerificationLinkRouteArgs> {
  PhoneVerificationLinkRoute({
    required PhoneLinkRequired link,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         PhoneVerificationLinkRoute.name,
         args: PhoneVerificationLinkRouteArgs(link: link, key: key),
         initialChildren: children,
       );

  static const String name = 'PhoneVerificationLinkRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<PhoneVerificationLinkRouteArgs>();
      return WrappedRoute(
        child: PhoneVerificationLinkScreen(link: args.link, key: args.key),
      );
    },
  );
}

class PhoneVerificationLinkRouteArgs {
  const PhoneVerificationLinkRouteArgs({required this.link, this.key});

  final PhoneLinkRequired link;

  final Key? key;

  @override
  String toString() {
    return 'PhoneVerificationLinkRouteArgs{link: $link, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PhoneVerificationLinkRouteArgs) return false;
    return link == other.link && key == other.key;
  }

  @override
  int get hashCode => link.hashCode ^ key.hashCode;
}

/// generated route for
/// [PhoneVerificationPhoneScreen]
class PhoneVerificationPhoneRoute extends PageRouteInfo<void> {
  const PhoneVerificationPhoneRoute({List<PageRouteInfo>? children})
    : super(PhoneVerificationPhoneRoute.name, initialChildren: children);

  static const String name = 'PhoneVerificationPhoneRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const PhoneVerificationPhoneScreen());
    },
  );
}

/// generated route for
/// [PhoneVerificationWrapperScreen]
class PhoneVerificationWrapperRoute extends PageRouteInfo<void> {
  const PhoneVerificationWrapperRoute({List<PageRouteInfo>? children})
    : super(PhoneVerificationWrapperRoute.name, initialChildren: children);

  static const String name = 'PhoneVerificationWrapperRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const PhoneVerificationWrapperScreen();
    },
  );
}

/// generated route for
/// [RegistrationBirthDateScreen]
class RegistrationBirthDateRoute extends PageRouteInfo<void> {
  const RegistrationBirthDateRoute({List<PageRouteInfo>? children})
    : super(RegistrationBirthDateRoute.name, initialChildren: children);

  static const String name = 'RegistrationBirthDateRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RegistrationBirthDateScreen();
    },
  );
}

/// generated route for
/// [RegistrationConsentsScreen]
class RegistrationConsentsRoute extends PageRouteInfo<void> {
  const RegistrationConsentsRoute({List<PageRouteInfo>? children})
    : super(RegistrationConsentsRoute.name, initialChildren: children);

  static const String name = 'RegistrationConsentsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RegistrationConsentsScreen();
    },
  );
}

/// generated route for
/// [RegistrationProfileScreen]
class RegistrationProfileRoute extends PageRouteInfo<void> {
  const RegistrationProfileRoute({List<PageRouteInfo>? children})
    : super(RegistrationProfileRoute.name, initialChildren: children);

  static const String name = 'RegistrationProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RegistrationProfileScreen();
    },
  );
}

/// generated route for
/// [RegistrationScreen]
class RegistrationRoute extends PageRouteInfo<void> {
  const RegistrationRoute({List<PageRouteInfo>? children})
    : super(RegistrationRoute.name, initialChildren: children);

  static const String name = 'RegistrationRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const RegistrationScreen());
    },
  );
}

/// generated route for
/// [RegistrationStopScreen]
class RegistrationStopRoute extends PageRouteInfo<RegistrationStopRouteArgs> {
  RegistrationStopRoute({
    required RegistrationAgeFailure failure,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         RegistrationStopRoute.name,
         args: RegistrationStopRouteArgs(failure: failure, key: key),
         initialChildren: children,
       );

  static const String name = 'RegistrationStopRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<RegistrationStopRouteArgs>();
      return RegistrationStopScreen(failure: args.failure, key: args.key);
    },
  );
}

class RegistrationStopRouteArgs {
  const RegistrationStopRouteArgs({required this.failure, this.key});

  final RegistrationAgeFailure failure;

  final Key? key;

  @override
  String toString() {
    return 'RegistrationStopRouteArgs{failure: $failure, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RegistrationStopRouteArgs) return false;
    return failure == other.failure && key == other.key;
  }

  @override
  int get hashCode => failure.hashCode ^ key.hashCode;
}

/// generated route for
/// [RiskAcknowledgmentScreen]
class RiskAcknowledgmentRoute
    extends PageRouteInfo<RiskAcknowledgmentRouteArgs> {
  RiskAcknowledgmentRoute({
    required String kind,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         RiskAcknowledgmentRoute.name,
         args: RiskAcknowledgmentRouteArgs(kind: kind, key: key),
         rawPathParams: {'kind': kind},
         initialChildren: children,
       );

  static const String name = 'RiskAcknowledgmentRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<RiskAcknowledgmentRouteArgs>(
        orElse: () =>
            RiskAcknowledgmentRouteArgs(kind: pathParams.getString('kind')),
      );
      return WrappedRoute(
        child: RiskAcknowledgmentScreen(kind: args.kind, key: args.key),
      );
    },
  );
}

class RiskAcknowledgmentRouteArgs {
  const RiskAcknowledgmentRouteArgs({required this.kind, this.key});

  final String kind;

  final Key? key;

  @override
  String toString() {
    return 'RiskAcknowledgmentRouteArgs{kind: $kind, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! RiskAcknowledgmentRouteArgs) return false;
    return kind == other.kind && key == other.key;
  }

  @override
  int get hashCode => kind.hashCode ^ key.hashCode;
}
