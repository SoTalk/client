import 'package:equatable/equatable.dart';

class Group extends Equatable {
  final String id;
  final String conversationId;
  final String name;
  final String? description;
  final String? avatar;
  final String creatorId;
  final int maxMembers;
  final int memberCount;
  final Map<String, dynamic>? settings;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Group({
    required this.id,
    required this.conversationId,
    required this.name,
    this.description,
    this.avatar,
    required this.creatorId,
    this.maxMembers = 256,
    this.memberCount = 0,
    this.settings,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        conversationId,
        name,
        description,
        avatar,
        creatorId,
        maxMembers,
        memberCount,
        settings,
        createdAt,
        updatedAt,
      ];

  Group copyWith({
    String? id,
    String? conversationId,
    String? name,
    String? description,
    String? avatar,
    String? creatorId,
    int? maxMembers,
    int? memberCount,
    Map<String, dynamic>? settings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Group(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      name: name ?? this.name,
      description: description ?? this.description,
      avatar: avatar ?? this.avatar,
      creatorId: creatorId ?? this.creatorId,
      maxMembers: maxMembers ?? this.maxMembers,
      memberCount: memberCount ?? this.memberCount,
      settings: settings ?? this.settings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Check if group is full
  bool get isFull => memberCount >= maxMembers;

  // Check if user can add members
  bool canAddMembers(String userId) {
    return userId == creatorId && !isFull;
  }
}
