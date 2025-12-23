// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String,
  walletAddress: json['wallet_address'] as String,
  username: json['username'] as String,
  avatar: json['avatar'] as String?,
  publicKey: json['public_key'] as String?,
  status: json['status'] as String,
  isOnline: json['is_online'] as bool? ?? false,
  lastSeen: json['last_seen'] == null
      ? null
      : DateTime.parse(json['last_seen'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'wallet_address': instance.walletAddress,
  'username': instance.username,
  'avatar': instance.avatar,
  'public_key': instance.publicKey,
  'status': instance.status,
  'is_online': instance.isOnline,
  'last_seen': instance.lastSeen?.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
