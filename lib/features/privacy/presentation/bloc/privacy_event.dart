import 'package:equatable/equatable.dart';
import '../../domain/entities/privacy_settings.dart';

abstract class PrivacyEvent extends Equatable {
  const PrivacyEvent();

  @override
  List<Object?> get props => [];
}

class LoadPrivacySettings extends PrivacyEvent {
  const LoadPrivacySettings();
}

class UpdatePrivacySettingsEvent extends PrivacyEvent {
  final Visibility? profilePhotoVisibility;
  final Visibility? lastSeenVisibility;
  final Visibility? statusVisibility;
  final bool? readReceiptsEnabled;
  final bool? typingIndicatorEnabled;

  const UpdatePrivacySettingsEvent({
    this.profilePhotoVisibility,
    this.lastSeenVisibility,
    this.statusVisibility,
    this.readReceiptsEnabled,
    this.typingIndicatorEnabled,
  });

  @override
  List<Object?> get props => [
        profilePhotoVisibility,
        lastSeenVisibility,
        statusVisibility,
        readReceiptsEnabled,
        typingIndicatorEnabled,
      ];
}

class LoadBlockedUsers extends PrivacyEvent {
  const LoadBlockedUsers();
}

class BlockUserEvent extends PrivacyEvent {
  final String userId;

  const BlockUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UnblockUserEvent extends PrivacyEvent {
  final String userId;

  const UnblockUserEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
