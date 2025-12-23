import 'package:equatable/equatable.dart';

class Channel extends Equatable {
  final String id;
  final String conversationId;
  final String name;
  final String username;
  final String? description;
  final String? avatar;
  final String ownerId;
  final bool isPublic;
  final int subscriberCount;
  final Map<String, dynamic>? settings;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Channel({
    required this.id,
    required this.conversationId,
    required this.name,
    required this.username,
    this.description,
    this.avatar,
    required this.ownerId,
    this.isPublic = true,
    this.subscriberCount = 0,
    this.settings,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        conversationId,
        name,
        username,
        description,
        avatar,
        ownerId,
        isPublic,
        subscriberCount,
        settings,
        createdAt,
        updatedAt,
      ];

  Channel copyWith({
    String? id,
    String? conversationId,
    String? name,
    String? username,
    String? description,
    String? avatar,
    String? ownerId,
    bool? isPublic,
    int? subscriberCount,
    Map<String, dynamic>? settings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Channel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      name: name ?? this.name,
      username: username ?? this.username,
      description: description ?? this.description,
      avatar: avatar ?? this.avatar,
      ownerId: ownerId ?? this.ownerId,
      isPublic: isPublic ?? this.isPublic,
      subscriberCount: subscriberCount ?? this.subscriberCount,
      settings: settings ?? this.settings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Check if user is owner
  bool isOwner(String userId) => userId == ownerId;
}
