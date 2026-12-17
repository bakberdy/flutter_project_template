import 'package:client_profile/src/features/data_export/data/api/data_export_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The data export operations. The request goes through [ApiClient]: it
/// answers 202 (a new export) or 200 (the export of the last 24 h) with the
/// same body, and the generated client accepts one status.
abstract interface class DataExportRemoteDataSource {
  Future<UserDataExportResponse> request();

  Future<UserDataExportResponse> get(String exportId);

  Future<UserDataExportDownloadResponse> download(String exportId);
}

@Singleton(as: DataExportRemoteDataSource)
class DataExportRemoteDataSourceImpl implements DataExportRemoteDataSource {
  DataExportRemoteDataSourceImpl(
    @Named('protectedApiClient') this._apiClient,
    this._api,
  );

  static const requestPath = '/v1/users/me/data-exports';

  final ApiClient _apiClient;
  final DataExportApi _api;

  @override
  Future<UserDataExportResponse> request() async {
    final response = await _apiClient.post<Map<String, dynamic>>(requestPath);
    return UserDataExportResponse.fromJson(
      response.data ??
          (throw const FormatException('Missing data export response')),
    );
  }

  @override
  Future<UserDataExportResponse> get(String exportId) =>
      _api.users.usersGetDataExport(exportId: exportId);

  @override
  Future<UserDataExportDownloadResponse> download(String exportId) =>
      _api.users.usersGetDataExportDownload(exportId: exportId);
}
