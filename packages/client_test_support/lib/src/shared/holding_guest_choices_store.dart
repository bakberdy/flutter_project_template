import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart' show Left, Unit;
import 'package:shared/shared.dart';

/// The operation name of [GuestChoicesStore.finish] in [FakeCallControl]
/// (a hold point and a failure point, like a fake remote data source).
const guestChoicesFinishOp = 'guest_choices.finish';

/// The real store with [FakeCallControl] in front of `finish`: it can be
/// held, and a queued failure makes it answer with a failure and store
/// nothing.
class HoldingGuestChoicesStore implements GuestChoicesStore {
  const HoldingGuestChoicesStore(this._store);

  final GuestChoicesStore _store;

  @override
  FutureEither<bool> isOnboardingDone() => _store.isOnboardingDone();

  @override
  FutureEither<GuestChoices> read() => _store.read();

  @override
  FutureEither<Unit> finish(GuestChoices? choices) async {
    try {
      await FakeCallControl.instance.enter(guestChoicesFinishOp);
    } on Object {
      return const Left(UnknownFailure(source: 'HoldingGuestChoicesStore'));
    }
    return _store.finish(choices);
  }

  @override
  FutureEither<Unit> clear() => _store.clear();
}
