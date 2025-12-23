import '../../domain/entities/notification_settings.dart';

class NotificationSettingsModel {
  final bool messagesEnabled;
  final bool groupsEnabled;
  final bool channelsEnabled;
  final bool paymentsEnabled;
  final bool mentionsEnabled;
  final bool reactionsEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;

  NotificationSettingsModel({
    required this.messagesEnabled,
    required this.groupsEnabled,
    required this.channelsEnabled,
    required this.paymentsEnabled,
    required this.mentionsEnabled,
    required this.reactionsEnabled,
    required this.soundEnabled,
    required this.vibrationEnabled,
  });

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsModel(
      messagesEnabled: json['messages_enabled'] as bool,
      groupsEnabled: json['groups_enabled'] as bool,
      channelsEnabled: json['channels_enabled'] as bool,
      paymentsEnabled: json['payments_enabled'] as bool,
      mentionsEnabled: json['mentions_enabled'] as bool,
      reactionsEnabled: json['reactions_enabled'] as bool,
      soundEnabled: json['sound_enabled'] as bool,
      vibrationEnabled: json['vibration_enabled'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messages_enabled': messagesEnabled,
      'groups_enabled': groupsEnabled,
      'channels_enabled': channelsEnabled,
      'payments_enabled': paymentsEnabled,
      'mentions_enabled': mentionsEnabled,
      'reactions_enabled': reactionsEnabled,
      'sound_enabled': soundEnabled,
      'vibration_enabled': vibrationEnabled,
    };
  }

  NotificationSettingsModel copyWith({
    bool? messagesEnabled,
    bool? groupsEnabled,
    bool? channelsEnabled,
    bool? paymentsEnabled,
    bool? mentionsEnabled,
    bool? reactionsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) {
    return NotificationSettingsModel(
      messagesEnabled: messagesEnabled ?? this.messagesEnabled,
      groupsEnabled: groupsEnabled ?? this.groupsEnabled,
      channelsEnabled: channelsEnabled ?? this.channelsEnabled,
      paymentsEnabled: paymentsEnabled ?? this.paymentsEnabled,
      mentionsEnabled: mentionsEnabled ?? this.mentionsEnabled,
      reactionsEnabled: reactionsEnabled ?? this.reactionsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    );
  }

  /// Convert model to domain entity
  NotificationSettings toEntity() {
    return NotificationSettings(
      messagesEnabled: messagesEnabled,
      groupsEnabled: groupsEnabled,
      channelsEnabled: channelsEnabled,
      paymentsEnabled: paymentsEnabled,
      mentionsEnabled: mentionsEnabled,
      reactionsEnabled: reactionsEnabled,
      soundEnabled: soundEnabled,
      vibrationEnabled: vibrationEnabled,
    );
  }
}
