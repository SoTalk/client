import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/privacy_settings.dart';

part 'privacy_settings_model.g.dart';

/// Privacy settings data model for API responses
@JsonSerializable()
class PrivacySettingsModel {
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'profile_photo_visibility')
  final Visibility profilePhotoVisibility;
  @JsonKey(name: 'last_seen_visibility')
  final Visibility lastSeenVisibility;
  @JsonKey(name: 'status_visibility')
  final Visibility statusVisibility;
  @JsonKey(name: 'read_receipts_enabled')
  final bool readReceiptsEnabled;
  @JsonKey(name: 'typing_indicator_enabled')
  final bool typingIndicatorEnabled;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  PrivacySettingsModel({
    required this.userId,
    this.profilePhotoVisibility = Visibility.everyone,
    this.lastSeenVisibility = Visibility.everyone,
    this.statusVisibility = Visibility.everyone,
    this.readReceiptsEnabled = true,
    this.typingIndicatorEnabled = true,
    required this.updatedAt,
  });

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) =>
      _$PrivacySettingsModelFromJson(json);

  Map<String, dynamic> toJson() => _$PrivacySettingsModelToJson(this);

  PrivacySettings toEntity() {
    return PrivacySettings(
      userId: userId,
      profilePhotoVisibility: profilePhotoVisibility,
      lastSeenVisibility: lastSeenVisibility,
      statusVisibility: statusVisibility,
      readReceiptsEnabled: readReceiptsEnabled,
      typingIndicatorEnabled: typingIndicatorEnabled,
      updatedAt: updatedAt,
    );
  }

  factory PrivacySettingsModel.fromEntity(PrivacySettings settings) {
    return PrivacySettingsModel(
      userId: settings.userId,
      profilePhotoVisibility: settings.profilePhotoVisibility,
      lastSeenVisibility: settings.lastSeenVisibility,
      statusVisibility: settings.statusVisibility,
      readReceiptsEnabled: settings.readReceiptsEnabled,
      typingIndicatorEnabled: settings.typingIndicatorEnabled,
      updatedAt: settings.updatedAt,
    );
  }
}
