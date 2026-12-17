import 'package:client_profile/src/features/data_export/domain/services/use_case_data_export_downloader.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockOpen extends Mock implements OpenDataExportUseCase {}

void main() {
  late _MockOpen open;
  late UseCaseDataExportDownloader downloader;

  setUp(() {
    open = _MockOpen();
    downloader = UseCaseDataExportDownloader(open);
  });

  test('opens the export of the id with the export use case', () async {
    when(() => open(any())).thenAnswer((_) async => const Right(unit));

    final result = await downloader.download('e-1');

    expect(result, const Right<Failure, Unit>(unit));
    verify(() => open('e-1')).called(1);
  });

  test('a failure comes back as it is', () async {
    const failure = NoConnectionFailure(source: 't');
    when(() => open(any())).thenAnswer((_) async => const Left(failure));

    expect(
      await downloader.download('e-1'),
      const Left<Failure, Unit>(failure),
    );
  });
}
