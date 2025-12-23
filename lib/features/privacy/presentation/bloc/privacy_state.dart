import 'package:equatable/equatable.dart';
import '../../domain/entities/blocked_user.dart';
import '../../domain/entities/privacy_settings.dart';

abstract class PrivacyState extends Equatable {
  const PrivacyState();

  @override
  List<Object?> get props => [];
}

class PrivacyInitial extends PrivacyState {
  const PrivacyInitial();
}

class PrivacyLoading extends PrivacyState {
  const PrivacyLoading();
}

class PrivacySettingsLoaded extends PrivacyState {
  final PrivacySettings settings;

  const PrivacySettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

class PrivacySettingsUpdated extends PrivacyState {
  final PrivacySettings settings;

  const PrivacySettingsUpdated(this.settings);

  @override
  List<Object?> get props => [settings];
}

class BlockedUsersLoaded extends PrivacyState {
  final List<BlockedUser> blockedUsers;

  const BlockedUsersLoaded(this.blockedUsers);

  @override
  List<Object?> get props => [blockedUsers];
}

class UserBlocked extends PrivacyState {
  const UserBlocked();
}

class UserUnblocked extends PrivacyState {
  const UserUnblocked();
}

class PrivacyError extends PrivacyState {
  final String message;

  const PrivacyError(this.message);

  @override
  List<Object?> get props => [message];
}
