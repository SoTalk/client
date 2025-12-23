import 'package:equatable/equatable.dart';

class GroupSettings extends Equatable {
  final bool onlyAdminsCanMessage;
  final bool onlyAdminsCanAddMembers;
  final bool membersCanEditInfo;
  final bool membersCanPinMessages;
  final bool muteNotifications;

  const GroupSettings({
    this.onlyAdminsCanMessage = false,
    this.onlyAdminsCanAddMembers = false,
    this.membersCanEditInfo = false,
    this.membersCanPinMessages = false,
    this.muteNotifications = false,
  });

  @override
  List<Object?> get props => [
        onlyAdminsCanMessage,
        onlyAdminsCanAddMembers,
        membersCanEditInfo,
        membersCanPinMessages,
        muteNotifications,
      ];

  GroupSettings copyWith({
    bool? onlyAdminsCanMessage,
    bool? onlyAdminsCanAddMembers,
    bool? membersCanEditInfo,
    bool? membersCanPinMessages,
    bool? muteNotifications,
  }) {
    return GroupSettings(
      onlyAdminsCanMessage: onlyAdminsCanMessage ?? this.onlyAdminsCanMessage,
      onlyAdminsCanAddMembers: onlyAdminsCanAddMembers ?? this.onlyAdminsCanAddMembers,
      membersCanEditInfo: membersCanEditInfo ?? this.membersCanEditInfo,
      membersCanPinMessages: membersCanPinMessages ?? this.membersCanPinMessages,
      muteNotifications: muteNotifications ?? this.muteNotifications,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'only_admins_can_message': onlyAdminsCanMessage,
      'only_admins_can_add_members': onlyAdminsCanAddMembers,
      'members_can_edit_info': membersCanEditInfo,
      'members_can_pin_messages': membersCanPinMessages,
      'mute_notifications': muteNotifications,
    };
  }

  factory GroupSettings.fromJson(Map<String, dynamic> json) {
    return GroupSettings(
      onlyAdminsCanMessage: json['only_admins_can_message'] ?? false,
      onlyAdminsCanAddMembers: json['only_admins_can_add_members'] ?? false,
      membersCanEditInfo: json['members_can_edit_info'] ?? false,
      membersCanPinMessages: json['members_can_pin_messages'] ?? false,
      muteNotifications: json['mute_notifications'] ?? false,
    );
  }
}
