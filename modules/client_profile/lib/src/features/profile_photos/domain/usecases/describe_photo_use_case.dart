import 'dart:async';

import 'package:client_profile/src/common/domain/own_profile_changes.dart';
import 'package:client_profile/src/features/profile_photos/domain/analytics/profile_photos_events.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class DescribePhotoParams extends Equatable {
  const DescribePhotoParams({required this.mediaId, required this.text});

  final String mediaId;
  final String text;

  @override
  List<Object?> get props => [mediaId, text];
}

/// Saves the description (alt text) of a photo (BRQ-02 S9 step 4, R12): at
/// most 120 characters after trimming; an empty text clears it. A text over
/// the limit is cut to it. Tells [OwnProfileChanges].
@lazySingleton
class DescribePhotoUseCase extends UseCase<Unit, DescribePhotoParams> {
  DescribePhotoUseCase(this._repository, this._changes);

  /// The longest description (BRQ-02 R12).
  static const maxLength = 120;

  final ProfilePhotosRepository _repository;
  final OwnProfileChanges _changes;

  @override
  FutureEither<Unit> call(DescribePhotoParams params) async {
    final trimmed = params.text.trim();
    final text = String.fromCharCodes(trimmed.runes.take(maxLength));
    final result = await _repository.describe(
      mediaId: params.mediaId,
      description: text.isEmpty ? null : text,
    );
    return result.fold<Either<Failure, Unit>>(
      (failure) {
        unawaited(
          Analytics.track(
            ProfilePhotosUseCaseEvent.failure('describe', failure),
          ),
        );
        return Left(failure);
      },
      (_) {
        _changes.notify();
        return const Right(unit);
      },
    );
  }
}
