import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/block_user.dart';
import '../../domain/usecases/get_blocked_users.dart';
import '../../domain/usecases/get_privacy_settings.dart';
import '../../domain/usecases/unblock_user.dart';
import '../../domain/usecases/update_privacy_settings.dart';
import 'privacy_event.dart';
import 'privacy_state.dart';

@injectable
class PrivacyBloc extends Bloc<PrivacyEvent, PrivacyState> {
  final GetPrivacySettings getPrivacySettings;
  final UpdatePrivacySettings updatePrivacySettings;
  final BlockUser blockUser;
  final UnblockUser unblockUser;
  final GetBlockedUsers getBlockedUsers;

  PrivacyBloc({
    required this.getPrivacySettings,
    required this.updatePrivacySettings,
    required this.blockUser,
    required this.unblockUser,
    required this.getBlockedUsers,
  }) : super(const PrivacyInitial()) {
    on<LoadPrivacySettings>(_onLoadPrivacySettings);
    on<UpdatePrivacySettingsEvent>(_onUpdatePrivacySettings);
    on<LoadBlockedUsers>(_onLoadBlockedUsers);
    on<BlockUserEvent>(_onBlockUser);
    on<UnblockUserEvent>(_onUnblockUser);
  }

  Future<void> _onLoadPrivacySettings(
    LoadPrivacySettings event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(const PrivacyLoading());

    final result = await getPrivacySettings();
    result.fold(
      (failure) => emit(PrivacyError(failure.message)),
      (settings) => emit(PrivacySettingsLoaded(settings)),
    );
  }

  Future<void> _onUpdatePrivacySettings(
    UpdatePrivacySettingsEvent event,
    Emitter<PrivacyState> emit,
  ) async {
    // Get current settings from state
    final currentState = state;
    if (currentState is! PrivacySettingsLoaded &&
        currentState is! PrivacySettingsUpdated) {
      emit(const PrivacyError('Cannot update settings: current settings not loaded'));
      return;
    }

    final currentSettings = currentState is PrivacySettingsLoaded
        ? currentState.settings
        : (currentState as PrivacySettingsUpdated).settings;

    // Don't emit loading state - keep UI stable for smooth transitions

    // Merge with current settings (only update non-null values)
    final result = await updatePrivacySettings(
      profilePhotoVisibility: event.profilePhotoVisibility ?? currentSettings.profilePhotoVisibility,
      lastSeenVisibility: event.lastSeenVisibility ?? currentSettings.lastSeenVisibility,
      statusVisibility: event.statusVisibility ?? currentSettings.statusVisibility,
      readReceiptsEnabled: event.readReceiptsEnabled ?? currentSettings.readReceiptsEnabled,
      typingIndicatorEnabled: event.typingIndicatorEnabled ?? currentSettings.typingIndicatorEnabled,
    );

    result.fold(
      (failure) => emit(PrivacyError(failure.message)),
      (settings) => emit(PrivacySettingsUpdated(settings)),
    );
  }

  Future<void> _onLoadBlockedUsers(
    LoadBlockedUsers event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(const PrivacyLoading());

    final result = await getBlockedUsers();
    result.fold(
      (failure) => emit(PrivacyError(failure.message)),
      (blockedUsers) => emit(BlockedUsersLoaded(blockedUsers)),
    );
  }

  Future<void> _onBlockUser(
    BlockUserEvent event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(const PrivacyLoading());

    final result = await blockUser(event.userId);
    result.fold(
      (failure) => emit(PrivacyError(failure.message)),
      (_) => emit(const UserBlocked()),
    );
  }

  Future<void> _onUnblockUser(
    UnblockUserEvent event,
    Emitter<PrivacyState> emit,
  ) async {
    emit(const PrivacyLoading());

    final result = await unblockUser(event.userId);
    result.fold(
      (failure) => emit(PrivacyError(failure.message)),
      (_) => emit(const UserUnblocked()),
    );
  }
}
