import 'dart:convert';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/src/features/guest/domain/entities/guest_choices.dart';

/// The guest's onboarding state on the device (BRQ-01 S1, R2): whether the
/// onboarding was shown (finished or skipped) and the choices made. It is
/// read by the feed (ranking), the registration (prefill) and the app (first
/// launch). Nothing here is ever sent to a server. A storage error is a
/// failure, never a throw.
abstract interface class GuestChoicesStore {
  /// The onboarding was finished or skipped.
  FutureEither<bool> isOnboardingDone();

  /// The choices; empty when skipped or never made.
  FutureEither<GuestChoices> read();

  /// Stores [choices] (null: skipped) and marks the onboarding done.
  FutureEither<Unit> finish(GuestChoices? choices);

  /// Forgets everything (the account took over, or the user asked).
  FutureEither<Unit> clear();
}

/// [GuestChoicesStore] on the [LocalStorage] of the device. An unreadable
/// value reads as empty.
class LocalGuestChoicesStore implements GuestChoicesStore {
  const LocalGuestChoicesStore(this._storage);

  static const doneKey = 'guest_onboarding_done';
  static const cityKey = 'guest_city_id';
  static const interestsKey = 'guest_interest_ids';

  final LocalStorage _storage;

  @override
  FutureEither<bool> isOnboardingDone() => _guard(
    'isOnboardingDone',
    () async => await _storage.read(key: doneKey) == 'true',
  );

  @override
  FutureEither<GuestChoices> read() => _guard('read', _read);

  Future<GuestChoices> _read() async {
    final city = await _storage.read(key: cityKey);
    final raw = await _storage.read(key: interestsKey);
    var interests = <String>[];
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          interests = [
            for (final id in decoded)
              if (id is String) id,
          ];
        }
      } on FormatException {
        // An unreadable list reads as empty.
      }
    }
    return GuestChoices(
      cityId: city == null || city.isEmpty ? null : city,
      interestIds: interests,
    );
  }

  @override
  FutureEither<Unit> finish(GuestChoices? choices) =>
      _guard('finish', () async {
        await _finish(choices);
        return unit;
      });

  Future<void> _finish(GuestChoices? choices) async {
    final city = choices?.cityId;
    if (city == null) {
      await _storage.delete(key: cityKey);
    } else {
      await _storage.write(key: cityKey, value: city);
    }
    final interests = choices?.interestIds ?? const <String>[];
    if (interests.isEmpty) {
      await _storage.delete(key: interestsKey);
    } else {
      await _storage.write(key: interestsKey, value: jsonEncode(interests));
    }
    await _storage.write(key: doneKey, value: 'true');
  }

  @override
  FutureEither<Unit> clear() => _guard('clear', () async {
    await _storage.delete(key: cityKey);
    await _storage.delete(key: interestsKey);
    await _storage.delete(key: doneKey);
    return unit;
  });

  FutureEither<T> _guard<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Object {
      return Left(UnknownFailure(source: '$runtimeType.$operation'));
    }
  }
}
