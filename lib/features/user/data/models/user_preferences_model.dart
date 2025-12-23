import '../../domain/entities/user_preferences.dart';

class UserPreferencesModel {
  final String language;
  final String theme;

  UserPreferencesModel({
    required this.language,
    required this.theme,
  });

  factory UserPreferencesModel.fromJson(Map<String, dynamic> json) {
    return UserPreferencesModel(
      language: json['language'] as String,
      theme: json['theme'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'language': language,
      'theme': theme,
    };
  }

  UserPreferencesModel copyWith({
    String? language,
    String? theme,
  }) {
    return UserPreferencesModel(
      language: language ?? this.language,
      theme: theme ?? this.theme,
    );
  }

  /// Convert model to domain entity
  UserPreferences toEntity() {
    return UserPreferences(
      language: language,
      theme: theme,
    );
  }
}
