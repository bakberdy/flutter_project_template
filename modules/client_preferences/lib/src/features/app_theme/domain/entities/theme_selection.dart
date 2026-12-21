import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// The theme the user chose; null until it is read.
class ThemeSelection extends Equatable {
  const ThemeSelection(this.theme);

  final UserTheme? theme;

  /// Whether [choice] can be chosen: every theme but the chosen one.
  bool canChoose(UserTheme choice) => choice != theme;

  @override
  List<Object?> get props => [theme];
}
