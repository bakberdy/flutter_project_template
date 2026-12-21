import 'package:client_profile/src/features/profile_tab/domain/usecases/get_app_build_details_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockGetAppInfo extends Mock implements GetAppInfoUseCase {}

const _info = AppInfo(
  appName: 'App',
  packageName: 'app.example',
  version: '1.0.0',
  buildNumber: '7',
  buildSignature: '',
  installerStore: null,
);

void main() {
  late _MockGetAppInfo getAppInfo;
  late GetAppBuildDetailsUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    getAppInfo = _MockGetAppInfo();
    useCase = GetAppBuildDetailsUseCase(getAppInfo);
  });

  test('tests run in debug mode, so the details are shown', () async {
    when(() => getAppInfo(any())).thenAnswer((_) async => const Right(_info));

    final details = (await useCase(const NoParams())).getOrElse(
      () => throw StateError('expected details'),
    );

    expect(details.appInfo, same(_info));
    expect(details.visible, isTrue);
  });

  test('a failure is passed on', () async {
    when(() => getAppInfo(any())).thenAnswer(
      (_) async => const Left(UnknownFailure(source: 'test')),
    );

    expect((await useCase(const NoParams())).isLeft(), isTrue);
  });
}
