import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class UpdateRegistrationConsentsParams extends Equatable {
  const UpdateRegistrationConsentsParams({
    required this.data,
    required this.id,
    required this.granted,
  });

  /// The documents shown and the consents ticked so far.
  final RegistrationData data;

  /// The consent that was ticked or unticked.
  final String id;

  /// Whether it is ticked now.
  final bool granted;

  @override
  List<Object?> get props => [data, id, granted];
}

/// Ticks or unticks one consent; an id the documents shown do not ask for
/// changes nothing.
@lazySingleton
class UpdateRegistrationConsentsUseCase
    extends UseCase<RegistrationData, UpdateRegistrationConsentsParams> {
  @override
  FutureEither<RegistrationData> call(
    UpdateRegistrationConsentsParams params,
  ) async => Right(
    RegistrationData(
      consents: params.data.consents,
      grantedIds: {
        for (final consent in params.data.consents)
          if (consent.id == params.id
              ? params.granted
              : params.data.grantedIds.contains(consent.id))
            consent.id,
      },
    ),
  );
}
