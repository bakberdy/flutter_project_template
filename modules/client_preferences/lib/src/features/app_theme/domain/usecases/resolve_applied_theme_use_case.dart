import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class ResolveAppliedThemeParams extends Equatable {
  const ResolveAppliedThemeParams({
    required this.themeMode,
    required this.systemThemeMode,
  });

  final UserTheme? themeMode;
  final UserTheme? systemThemeMode;

  @override
  List<Object?> get props => [themeMode, systemThemeMode];
}

/// The theme the app shows: the user's choice, or the system one when the
/// user chose "system" or nothing yet, light when that is unknown too.
@LazySingleton()
class ResolveAppliedThemeUseCase
    extends UseCase<UserTheme, ResolveAppliedThemeParams> {
  const ResolveAppliedThemeUseCase();

  @override
  FutureEither<UserTheme> call(ResolveAppliedThemeParams params) async => Right(
    switch (params.themeMode) {
      UserTheme.system || null => params.systemThemeMode ?? UserTheme.light,
      final UserTheme chosen => chosen,
    },
  );
}
