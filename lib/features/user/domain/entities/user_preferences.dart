import 'package:equatable/equatable.dart';

/// User preferences domain entity
class UserPreferences extends Equatable {
  final String language;
  final String theme;

  const UserPreferences({
    required this.language,
    required this.theme,
  });

  @override
  List<Object?> get props => [language, theme];

  UserPreferences copyWith({
    String? language,
    String? theme,
  }) {
    return UserPreferences(
      language: language ?? this.language,
      theme: theme ?? this.theme,
    );
  }
}
