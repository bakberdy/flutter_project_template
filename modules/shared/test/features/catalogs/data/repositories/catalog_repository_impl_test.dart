import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRemote extends Mock implements CatalogRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late CatalogRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    repository = CatalogRepositoryImpl(remote);
  });

  test('maps cities and passes the language', () async {
    when(() => remote.cities(languageCode: 'en')).thenAnswer(
      (_) async => {
        'items': [
          {
            'id': 'c1',
            'slug': 'almaty',
            'name': 'Almaty',
            'is_default': true,
          },
          {'slug': 'no-id', 'name': 'dropped'},
        ],
        'pagination': <String, dynamic>{},
      },
    );

    final result = await repository.cities(languageCode: 'en');

    expect(result.getOrElse(() => throw StateError('failed')), const [
      CatalogCity(id: 'c1', slug: 'almaty', name: 'Almaty', isDefault: true),
    ]);
  });

  test('maps categories in their curated order', () async {
    when(() => remote.categories(languageCode: 'ru')).thenAnswer(
      (_) async => {
        'items': [
          {'id': 'b', 'slug': 'music', 'name': 'Музыка', 'position': 3},
          {'id': 'a', 'slug': 'sports', 'name': 'Спорт', 'position': 0},
        ],
      },
    );

    final result = await repository.categories(languageCode: 'ru');

    expect(
      result.getOrElse(() => throw StateError('failed')).map((c) => c.slug),
      ['sports', 'music'],
    );
  });

  test('an empty page is an empty list', () async {
    when(
      () => remote.categories(languageCode: 'ru'),
    ).thenAnswer((_) async => const {});

    final result = await repository.categories(languageCode: 'ru');

    expect(result.getOrElse(() => throw StateError('failed')), isEmpty);
  });

  test('an exception becomes a failure', () async {
    when(
      () => remote.cities(languageCode: 'ru'),
    ).thenThrow(Exception('boom'));

    final result = await repository.cities(languageCode: 'ru');

    expect(result.isLeft(), isTrue);
  });
}
