import 'package:equatable/equatable.dart';

/// User domain entity
/// Matches backend User entity exactly
class User extends Equatable {
  final String id;
  final String walletAddress;
  final String username;
  final String displayName;
  final String? avatar;
  final String publicKey;
  final UserStatus status;
  final bool isOnline; // Real-time online status from WebSocket Hub
  final DateTime lastSeen;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.walletAddress,
    required this.username,
    required this.displayName,
    this.avatar,
    required this.publicKey,
    required this.status,
    this.isOnline = false,
    required this.lastSeen,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        walletAddress,
        username,
        displayName,
        avatar,
        publicKey,
        status,
        isOnline,
        lastSeen,
        createdAt,
        updatedAt,
      ];

  User copyWith({
    String? id,
    String? walletAddress,
    String? username,
    String? displayName,
    String? avatar,
    String? publicKey,
    UserStatus? status,
    bool? isOnline,
    DateTime? lastSeen,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      walletAddress: walletAddress ?? this.walletAddress,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      publicKey: publicKey ?? this.publicKey,
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// User status enum (matches backend exactly)
enum UserStatus {
  online,
  offline,
  away;

  String get value {
    switch (this) {
      case UserStatus.online:
        return 'online';
      case UserStatus.offline:
        return 'offline';
      case UserStatus.away:
        return 'away';
    }
  }

  static UserStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'online':
        return UserStatus.online;
      case 'offline':
        return UserStatus.offline;
      case 'away':
        return UserStatus.away;
      default:
        return UserStatus.offline;
    }
  }
}
