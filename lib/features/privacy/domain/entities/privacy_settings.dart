import 'package:equatable/equatable.dart';

enum Visibility {
  everyone,
  contacts,
  nobody,
}

class PrivacySettings extends Equatable {
  final String userId;
  final Visibility profilePhotoVisibility;
  final Visibility lastSeenVisibility;
  final Visibility statusVisibility;
  final bool readReceiptsEnabled;
  final bool typingIndicatorEnabled;
  final DateTime updatedAt;

  const PrivacySettings({
    required this.userId,
    this.profilePhotoVisibility = Visibility.everyone,
    this.lastSeenVisibility = Visibility.everyone,
    this.statusVisibility = Visibility.everyone,
    this.readReceiptsEnabled = true,
    this.typingIndicatorEnabled = true,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        userId,
        profilePhotoVisibility,
        lastSeenVisibility,
        statusVisibility,
        readReceiptsEnabled,
        typingIndicatorEnabled,
        updatedAt,
      ];

  PrivacySettings copyWith({
    String? userId,
    Visibility? profilePhotoVisibility,
    Visibility? lastSeenVisibility,
    Visibility? statusVisibility,
    bool? readReceiptsEnabled,
    bool? typingIndicatorEnabled,
    DateTime? updatedAt,
  }) {
    return PrivacySettings(
      userId: userId ?? this.userId,
      profilePhotoVisibility:
          profilePhotoVisibility ?? this.profilePhotoVisibility,
      lastSeenVisibility: lastSeenVisibility ?? this.lastSeenVisibility,
      statusVisibility: statusVisibility ?? this.statusVisibility,
      readReceiptsEnabled: readReceiptsEnabled ?? this.readReceiptsEnabled,
      typingIndicatorEnabled:
          typingIndicatorEnabled ?? this.typingIndicatorEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
