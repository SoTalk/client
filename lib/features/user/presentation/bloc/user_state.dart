import 'package:equatable/equatable.dart';

import '../../domain/entities/user_preferences.dart';
import '../../domain/entities/user_profile.dart';

/// Base class for all user states
abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class UserInitial extends UserState {
  const UserInitial();
}

/// Profile loading state
class UserProfileLoading extends UserState {
  const UserProfileLoading();
}

/// Profile loaded successfully
class UserProfileLoaded extends UserState {
  final UserProfile profile;

  const UserProfileLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// Profile update loading state
class UserProfileUpdating extends UserState {
  const UserProfileUpdating();
}

/// Profile updated successfully
class UserProfileUpdated extends UserState {
  final UserProfile profile;
  final String message;

  const UserProfileUpdated(this.profile, {this.message = 'Profile updated successfully'});

  @override
  List<Object?> get props => [profile, message];
}

/// Preferences loading state
class UserPreferencesLoading extends UserState {
  const UserPreferencesLoading();
}

/// Preferences loaded successfully
class UserPreferencesLoaded extends UserState {
  final UserPreferences preferences;

  const UserPreferencesLoaded(this.preferences);

  @override
  List<Object?> get props => [preferences];
}

/// Preferences update loading state
class UserPreferencesUpdating extends UserState {
  const UserPreferencesUpdating();
}

/// Preferences updated successfully
class UserPreferencesUpdated extends UserState {
  final UserPreferences preferences;
  final String message;

  const UserPreferencesUpdated(this.preferences, {this.message = 'Preferences updated successfully'});

  @override
  List<Object?> get props => [preferences, message];
}

/// Error state
class UserError extends UserState {
  final String message;

  const UserError(this.message);

  @override
  List<Object?> get props => [message];
}
