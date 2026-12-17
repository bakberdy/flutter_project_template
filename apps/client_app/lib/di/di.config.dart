// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:client_app/di/catalog_module.dart' as _i583;
import 'package:client_app/di/guest_choices_module.dart' as _i358;
import 'package:client_attendance/client_attendance.dart' as _i968;
import 'package:client_auth/client_auth.dart' as _i798;
import 'package:client_chats/client_chats.dart' as _i977;
import 'package:client_events/client_events.dart' as _i160;
import 'package:client_feed/client_feed.dart' as _i1010;
import 'package:client_notifications/client_notifications.dart' as _i692;
import 'package:client_plans/client_plans.dart' as _i634;
import 'package:client_preferences/client_preferences.dart' as _i344;
import 'package:client_profile/client_profile.dart' as _i559;
import 'package:client_safety/client_safety.dart' as _i646;
import 'package:core/core.dart' as _i494;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    await _i494.CorePackageModule().init(gh);
    await _i798.ClientAuthPackageModule().init(gh);
    await _i977.ClientChatsPackageModule().init(gh);
    await _i968.ClientAttendancePackageModule().init(gh);
    await _i160.ClientEventsPackageModule().init(gh);
    await _i559.ClientProfilePackageModule().init(gh);
    await _i344.ClientPreferencesPackageModule().init(gh);
    await _i1010.ClientFeedPackageModule().init(gh);
    await _i692.ClientNotificationsPackageModule().init(gh);
    await _i634.ClientPlansPackageModule().init(gh);
    await _i646.ClientSafetyPackageModule().init(gh);
    final catalogModule = _$CatalogModule();
    final guestChoicesModule = _$GuestChoicesModule();
    gh.lazySingleton<_i811.CatalogRepository>(
      () => catalogModule.catalogRepository(
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
      ),
    );
    gh.lazySingleton<_i811.GuestChoicesStore>(
      () => guestChoicesModule.guestChoicesStore(gh<_i494.LocalStorage>()),
    );
    return this;
  }
}

class _$CatalogModule extends _i583.CatalogModule {}

class _$GuestChoicesModule extends _i358.GuestChoicesModule {}
