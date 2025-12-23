import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/user.dart';

part 'user_model.g.dart';

/// User data model for API responses
/// Maps JSON from backend to domain User entity
@JsonSerializable()
class UserModel {
  final String id;
  @JsonKey(name: 'wallet_address')
  final String walletAddress;
  final String username;
  final String? avatar;
  @JsonKey(name: 'public_key')
  final String? publicKey;
  final String status;
  @JsonKey(name: 'is_online')
  final bool isOnline;
  @JsonKey(name: 'last_seen')
  final DateTime? lastSeen;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  UserModel({
    required this.id,
    required this.walletAddress,
    required this.username,
    this.avatar,
    this.publicKey,
    required this.status,
    this.isOnline = false,
    this.lastSeen,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// Convert model to domain entity
  User toEntity() {
    final now = DateTime.now();
    return User(
      id: id,
      walletAddress: walletAddress,
      username: username,
      displayName: username, // Use username as displayName
      avatar: avatar,
      publicKey: publicKey ?? walletAddress,
      status: UserStatus.fromString(status),
      isOnline: isOnline,
      lastSeen: lastSeen ?? now,
      createdAt: createdAt ?? now,
      updatedAt: updatedAt ?? now,
    );
  }

  /// Create model from domain entity
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      walletAddress: user.walletAddress,
      username: user.username,
      avatar: user.avatar,
      publicKey: user.publicKey,
      status: user.status.value,
      isOnline: user.isOnline,
      lastSeen: user.lastSeen,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }
}
