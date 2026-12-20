import 'package:client_preferences/src/features/app_language/data/storage/in_memory_app_language_holder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  test('emits nothing before the language is first held', () async {
    final holder = InMemoryAppLanguageHolder();
    final seen = <UserLanguage?>[];
    final subscription = holder.watch().listen(seen.add);
    await pumpEventQueue();
    expect(seen, isEmpty);
    await subscription.cancel();
  });

  test('a new listener gets the held language, then every change', () async {
    final holder = InMemoryAppLanguageHolder()..hold(UserLanguage.kk);
    final seen = <UserLanguage?>[];
    final subscription = holder.watch().listen(seen.add);
    await pumpEventQueue();
    holder
      ..hold(UserLanguage.kk)
      ..hold(null)
      ..hold(UserLanguage.en);
    await pumpEventQueue();
    expect(seen, [UserLanguage.kk, null, UserLanguage.en]);
    await subscription.cancel();
  });
}
