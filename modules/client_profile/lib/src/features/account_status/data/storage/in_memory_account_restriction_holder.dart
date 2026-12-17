import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Holds the account restriction details in memory only (Story 101.6,
/// D2): they come with a sign-in, a refresh or a refused operation and are
/// asked for again after a restart.
@Singleton(as: AccountRestrictionHolder)
class InMemoryAccountRestrictionHolder implements AccountRestrictionHolder {
  AccountRestriction? _restriction;

  @override
  AccountRestriction? get current => _restriction;

  @override
  void hold(AccountRestriction restriction) => _restriction = restriction;

  @override
  void clear() => _restriction = null;
}
