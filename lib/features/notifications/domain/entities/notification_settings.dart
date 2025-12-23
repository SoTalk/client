import 'package:equatable/equatable.dart';

/// Notification settings domain entity
class NotificationSettings extends Equatable {
  final bool messagesEnabled;
  final bool groupsEnabled;
  final bool channelsEnabled;
  final bool paymentsEnabled;
  final bool mentionsEnabled;
  final bool reactionsEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;

  const NotificationSettings({
    required this.messagesEnabled,
    required this.groupsEnabled,
    required this.channelsEnabled,
    required this.paymentsEnabled,
    required this.mentionsEnabled,
    required this.reactionsEnabled,
    required this.soundEnabled,
    required this.vibrationEnabled,
  });

  @override
  List<Object?> get props => [
        messagesEnabled,
        groupsEnabled,
        channelsEnabled,
        paymentsEnabled,
        mentionsEnabled,
        reactionsEnabled,
        soundEnabled,
        vibrationEnabled,
      ];

  NotificationSettings copyWith({
    bool? messagesEnabled,
    bool? groupsEnabled,
    bool? channelsEnabled,
    bool? paymentsEnabled,
    bool? mentionsEnabled,
    bool? reactionsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) {
    return NotificationSettings(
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
}
