import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/get_notification_settings.dart';
import '../../domain/usecases/update_notification_settings.dart';
import 'notification_event.dart';
import 'notification_state.dart';

/// BLoC for managing notifications and notification settings
@injectable
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final GetNotificationSettings getNotificationSettings;
  final UpdateNotificationSettings updateNotificationSettings;

  NotificationBloc({
    required this.getNotificationSettings,
    required this.updateNotificationSettings,
  }) : super(const NotificationInitial()) {
    on<LoadNotificationSettingsEvent>(_onLoadNotificationSettings);
    on<UpdateNotificationSettingsEvent>(_onUpdateNotificationSettings);
  }

  /// Handle load notification settings event
  Future<void> _onLoadNotificationSettings(
    LoadNotificationSettingsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(const NotificationSettingsLoading());

    final result = await getNotificationSettings();

    result.fold(
      (failure) => emit(NotificationError(failure.message)),
      (settings) => emit(NotificationSettingsLoaded(settings)),
    );
  }

  /// Handle update notification settings event
  Future<void> _onUpdateNotificationSettings(
    UpdateNotificationSettingsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    // Get current settings from state
    final currentState = state;
    if (currentState is! NotificationSettingsLoaded &&
        currentState is! NotificationSettingsUpdated) {
      emit(const NotificationError('Cannot update settings: current settings not loaded'));
      return;
    }

    final currentSettings = currentState is NotificationSettingsLoaded
        ? currentState.settings
        : (currentState as NotificationSettingsUpdated).settings;

    // Don't emit intermediate loading state - keep UI stable
    // The switches will update optimistically

    // Merge with current settings (only update non-null values)
    final result = await updateNotificationSettings(
      messagesEnabled: event.messagesEnabled ?? currentSettings.messagesEnabled,
      groupsEnabled: event.groupsEnabled ?? currentSettings.groupsEnabled,
      channelsEnabled: event.channelsEnabled ?? currentSettings.channelsEnabled,
      paymentsEnabled: event.paymentsEnabled ?? currentSettings.paymentsEnabled,
      mentionsEnabled: event.mentionsEnabled ?? currentSettings.mentionsEnabled,
      reactionsEnabled: event.reactionsEnabled ?? currentSettings.reactionsEnabled,
      soundEnabled: event.soundEnabled ?? currentSettings.soundEnabled,
      vibrationEnabled: event.vibrationEnabled ?? currentSettings.vibrationEnabled,
    );

    result.fold(
      (failure) => emit(NotificationError(failure.message)),
      (settings) => emit(NotificationSettingsUpdated(settings, message: 'Saved')),
    );
  }
}
