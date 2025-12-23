import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/get_preferences.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_preferences.dart';
import '../../domain/usecases/update_profile.dart';
import 'user_event.dart';
import 'user_state.dart';

/// BLoC for managing user profile and preferences
@injectable
class UserBloc extends Bloc<UserEvent, UserState> {
  final GetProfile getProfile;
  final UpdateProfile updateProfile;
  final GetPreferences getPreferences;
  final UpdatePreferences updatePreferences;

  UserBloc({
    required this.getProfile,
    required this.updateProfile,
    required this.getPreferences,
    required this.updatePreferences,
  }) : super(const UserInitial()) {
    on<LoadUserProfileEvent>(_onLoadUserProfile);
    on<UpdateUserProfileEvent>(_onUpdateUserProfile);
    on<LoadUserPreferencesEvent>(_onLoadUserPreferences);
    on<UpdateUserPreferencesEvent>(_onUpdateUserPreferences);
  }

  /// Handle load user profile event
  Future<void> _onLoadUserProfile(
    LoadUserProfileEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserProfileLoading());

    final result = await getProfile();

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (profile) => emit(UserProfileLoaded(profile)),
    );
  }

  /// Handle update user profile event
  Future<void> _onUpdateUserProfile(
    UpdateUserProfileEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserProfileUpdating());

    final result = await updateProfile(
      username: event.username,
      displayName: event.displayName,
      avatar: event.avatar,
      bio: event.bio,
    );

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (profile) => emit(UserProfileUpdated(profile)),
    );
  }

  /// Handle load user preferences event
  Future<void> _onLoadUserPreferences(
    LoadUserPreferencesEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserPreferencesLoading());

    final result = await getPreferences();

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (preferences) => emit(UserPreferencesLoaded(preferences)),
    );
  }

  /// Handle update user preferences event
  Future<void> _onUpdateUserPreferences(
    UpdateUserPreferencesEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserPreferencesUpdating());

    final result = await updatePreferences(
      language: event.language,
      theme: event.theme,
    );

    result.fold(
      (failure) => emit(UserError(failure.message)),
      (preferences) => emit(UserPreferencesUpdated(preferences)),
    );
  }
}
