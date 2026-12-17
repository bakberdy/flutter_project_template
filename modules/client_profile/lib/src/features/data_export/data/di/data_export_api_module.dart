import 'package:client_profile/src/features/data_export/data/api/data_export_api.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The generated data export client on the signed-in API client.
@module
abstract class DataExportApiModule {
  @lazySingleton
  DataExportApi dataExportApi(
    @Named('protectedApiClient') ApiClient apiClient,
  ) => apiClient.createGeneratedClient(DataExportApi.new);
}
