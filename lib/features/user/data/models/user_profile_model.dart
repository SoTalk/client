import '../../domain/entities/user_profile.dart';

class UserProfileModel {
  final String id;
  final String walletAddress;
  final String username;
  final String? avatar;
  final String? bio;
  final String status;
  final DateTime createdAt;
  // Activity stats
  final int messageCount;
  final int groupCount;
  final int channelCount;
  final int contactCount;
  final int transactionCount;

  UserProfileModel({
    required this.id,
    required this.walletAddress,
    required this.username,
    this.avatar,
    this.bio,
    required this.status,
    required this.createdAt,
    this.messageCount = 0,
    this.groupCount = 0,
    this.channelCount = 0,
    this.contactCount = 0,
    this.transactionCount = 0,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      walletAddress: json['wallet_address'] as String,
      username: json['username'] as String,
      avatar: json['avatar'] as String?,
      bio: json['bio'] as String?,
      status: json['status'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      messageCount: json['message_count'] as int? ?? 0,
      groupCount: json['group_count'] as int? ?? 0,
      channelCount: json['channel_count'] as int? ?? 0,
      contactCount: json['contact_count'] as int? ?? 0,
      transactionCount: json['transaction_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wallet_address': walletAddress,
      'username': username,
      if (avatar != null) 'avatar': avatar,
      if (bio != null) 'bio': bio,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  UserProfileModel copyWith({
    String? id,
    String? walletAddress,
    String? username,
    String? avatar,
    String? bio,
    String? status,
    DateTime? createdAt,
  }) {
    return UserProfileModel(
      id: id ?? this.id,
      walletAddress: walletAddress ?? this.walletAddress,
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert model to domain entity
  UserProfile toEntity() {
    return UserProfile(
      id: id,
      walletAddress: walletAddress,
      username: username,
      avatar: avatar,
      bio: bio,
      status: status,
      createdAt: createdAt,
      messageCount: messageCount,
      groupCount: groupCount,
      channelCount: channelCount,
      contactCount: contactCount,
      transactionCount: transactionCount,
    );
  }
}
