import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/group.dart';

part 'group_model.g.dart';

/// Group data model for API responses
@JsonSerializable()
class GroupModel {
  final String id;
  @JsonKey(name: 'conversation_id')
  final String conversationId;
  final String name;
  final String? description;
  final String? avatar;
  @JsonKey(name: 'creator_id')
  final String creatorId;
  @JsonKey(name: 'max_members')
  final int maxMembers;
  @JsonKey(name: 'member_count')
  final int memberCount;
  final Map<String, dynamic>? settings;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  GroupModel({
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

  factory GroupModel.fromJson(Map<String, dynamic> json) =>
      _$GroupModelFromJson(json);

  Map<String, dynamic> toJson() => _$GroupModelToJson(this);

  Group toEntity() {
    return Group(
      id: id,
      conversationId: conversationId,
      name: name,
      description: description,
      avatar: avatar,
      creatorId: creatorId,
      maxMembers: maxMembers,
      memberCount: memberCount,
      settings: settings,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory GroupModel.fromEntity(Group group) {
    return GroupModel(
      id: group.id,
      conversationId: group.conversationId,
      name: group.name,
      description: group.description,
      avatar: group.avatar,
      creatorId: group.creatorId,
      maxMembers: group.maxMembers,
      memberCount: group.memberCount,
      settings: group.settings,
      createdAt: group.createdAt,
      updatedAt: group.updatedAt,
    );
  }
}
