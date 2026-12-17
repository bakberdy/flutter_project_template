import 'dart:async';

import 'package:client_auth/src/features/auth/data/providers/google_client_ids.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

/// [GoogleIdentityProvider] on `google_sign_in`, configured from
/// `GOOGLE_IOS_CLIENT_ID` and `GOOGLE_SERVER_CLIENT_ID` (Story 101.4, D3):
/// iOS needs the iOS client id, Android the server client id; without it
/// the provider is not offered.
@Singleton(as: GoogleIdentityProvider)
class GoogleSignInIdentityProvider implements GoogleIdentityProvider {
  GoogleSignInIdentityProvider(this._clientIds);

  final GoogleClientIds _clientIds;
  Future<void>? _initialization;

  String get _iosClientId => _clientIds.ios;

  String get _serverClientId => _clientIds.server;

  @override
  Either<Failure, bool> get isAvailable {
    if (kIsWeb) return const Right(false);
    return Right(switch (defaultTargetPlatform) {
      TargetPlatform.iOS => _iosClientId.isNotEmpty,
      TargetPlatform.android => _serverClientId.isNotEmpty,
      _ => false,
    });
  }

  @override
  FutureEither<String> requestIdToken() async {
    final source = '$runtimeType.requestIdToken';
    final signIn = GoogleSignIn.instance;
    try {
      await (_initialization ??= signIn.initialize(
        clientId: defaultTargetPlatform == TargetPlatform.iOS
            ? _iosClientId
            : null,
        serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
      ));
    } on Object {
      // A later tap tries the configuration again.
      _initialization = null;
      return Left(
        ProviderSdkFailure(provider: IdentityProvider.google, source: source),
      );
    }
    if (!signIn.supportsAuthenticate()) {
      return Left(
        ProviderSdkFailure(provider: IdentityProvider.google, source: source),
      );
    }
    try {
      final account = await signIn.authenticate();
      final idToken = account.authentication.idToken;
      // Only the token is needed: the next tap shows the picker again.
      unawaited(signIn.signOut().catchError((Object _) {}));
      if (idToken == null || idToken.isEmpty) {
        return Left(
          ProviderSdkFailure(provider: IdentityProvider.google, source: source),
        );
      }
      return Right(idToken);
    } on GoogleSignInException catch (error) {
      return Left(
        error.code == GoogleSignInExceptionCode.canceled
            ? ProviderSignInCancelledFailure(
                provider: IdentityProvider.google,
                source: source,
              )
            : ProviderSdkFailure(
                provider: IdentityProvider.google,
                source: source,
              ),
      );
    } on Object {
      return Left(
        ProviderSdkFailure(provider: IdentityProvider.google, source: source),
      );
    }
  }
}
