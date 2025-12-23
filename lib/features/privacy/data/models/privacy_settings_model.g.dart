// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_settings_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrivacySettingsModel _$PrivacySettingsModelFromJson(
  Map<String, dynamic> json,
) => PrivacySettingsModel(
  userId: json['user_id'] as String,
  profilePhotoVisibility:
      $enumDecodeNullable(
        _$VisibilityEnumMap,
        json['profile_photo_visibility'],
      ) ??
      Visibility.everyone,
  lastSeenVisibility:
      $enumDecodeNullable(_$VisibilityEnumMap, json['last_seen_visibility']) ??
      Visibility.everyone,
  statusVisibility:
      $enumDecodeNullable(_$VisibilityEnumMap, json['status_visibility']) ??
      Visibility.everyone,
  readReceiptsEnabled: json['read_receipts_enabled'] as bool? ?? true,
  typingIndicatorEnabled: json['typing_indicator_enabled'] as bool? ?? true,
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PrivacySettingsModelToJson(
  PrivacySettingsModel instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'profile_photo_visibility':
      _$VisibilityEnumMap[instance.profilePhotoVisibility]!,
  'last_seen_visibility': _$VisibilityEnumMap[instance.lastSeenVisibility]!,
  'status_visibility': _$VisibilityEnumMap[instance.statusVisibility]!,
  'read_receipts_enabled': instance.readReceiptsEnabled,
  'typing_indicator_enabled': instance.typingIndicatorEnabled,
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$VisibilityEnumMap = {
  Visibility.everyone: 'everyone',
  Visibility.contacts: 'contacts',
  Visibility.nobody: 'nobody',
};
