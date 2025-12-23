import 'package:equatable/equatable.dart';

/// Base class for all user events
abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load user profile
class LoadUserProfileEvent extends UserEvent {
  const LoadUserProfileEvent();
}

/// Event to update user profile
class UpdateUserProfileEvent extends UserEvent {
  final String? username;
  final String? displayName;
  final String? avatar;
  final String? bio;

  const UpdateUserProfileEvent({
    this.username,
    this.displayName,
    this.avatar,
    this.bio,
  });

  @override
  List<Object?> get props => [username, displayName, avatar, bio];
}

/// Event to load user preferences
class LoadUserPreferencesEvent extends UserEvent {
  const LoadUserPreferencesEvent();
}

/// Event to update user preferences
class UpdateUserPreferencesEvent extends UserEvent {
  final String? language;
  final String? theme;

  const UpdateUserPreferencesEvent({
    this.language,
    this.theme,
  });

  @override
  List<Object?> get props => [language, theme];
}
