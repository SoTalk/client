import 'package:equatable/equatable.dart';

/// User profile domain entity
class UserProfile extends Equatable {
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

  const UserProfile({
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

  @override
  List<Object?> get props => [
        id,
        walletAddress,
        username,
        avatar,
        bio,
        status,
        createdAt,
        messageCount,
        groupCount,
        channelCount,
        contactCount,
        transactionCount,
      ];

  UserProfile copyWith({
    String? id,
    String? walletAddress,
    String? username,
    String? avatar,
    String? bio,
    String? status,
    DateTime? createdAt,
    int? messageCount,
    int? groupCount,
    int? channelCount,
    int? contactCount,
    int? transactionCount,
  }) {
    return UserProfile(
      id: id ?? this.id,
      walletAddress: walletAddress ?? this.walletAddress,
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      messageCount: messageCount ?? this.messageCount,
      groupCount: groupCount ?? this.groupCount,
      channelCount: channelCount ?? this.channelCount,
      contactCount: contactCount ?? this.contactCount,
      transactionCount: transactionCount ?? this.transactionCount,
    );
  }
}
