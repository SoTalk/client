import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/group_member.dart';
import '../models/group_member_model.dart';
import '../models/group_model.dart';

@lazySingleton
class GroupApi {
  final Dio _dio;

  GroupApi(this._dio);

  Future<GroupModel> createGroup(Map<String, dynamic> body) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/groups',
      data: body,
    );
    return GroupModel.fromJson(response.data['group']);
  }

  Future<GroupModel> getGroupDetails(String groupId) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/groups/$groupId',
    );
    return GroupModel.fromJson(response.data['group']);
  }

  Future<GroupModel> updateGroup(
    String groupId,
    Map<String, dynamic> body,
  ) async {
    final response = await _dio.put(
      '${ApiConstants.apiBaseUrl}/groups/$groupId',
      data: body,
    );
    return GroupModel.fromJson(response.data['group']);
  }

  Future<void> deleteGroup(String groupId) async {
    await _dio.delete(
      '${ApiConstants.apiBaseUrl}/groups/$groupId',
    );
  }

  Future<void> addMember(
    String groupId,
    Map<String, dynamic> body,
  ) async {
    await _dio.post(
      '${ApiConstants.apiBaseUrl}/groups/$groupId/members',
      data: body,
    );
  }

  Future<void> removeMember(String groupId, String userId) async {
    await _dio.delete(
      '${ApiConstants.apiBaseUrl}/groups/$groupId/members/$userId',
    );
  }

  Future<List<GroupMemberModel>> getGroupMembers(String groupId) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/groups/$groupId/members',
    );
    return (response.data as List)
        .map((json) => GroupMemberModel.fromJson(json))
        .toList();
  }

  Future<void> updateMemberRole(
    String groupId,
    String userId,
    MemberRole role,
  ) async {
    await _dio.put(
      '${ApiConstants.apiBaseUrl}/groups/$groupId/members/$userId/role',
      data: {'role': role.name},
    );
  }

  Future<void> updateGroupSettings(
    String groupId,
    Map<String, dynamic> settings,
  ) async {
    await _dio.put(
      '${ApiConstants.apiBaseUrl}/groups/$groupId/settings',
      data: settings,
    );
  }

  Future<void> leaveGroup(String groupId) async {
    await _dio.post(
      '${ApiConstants.apiBaseUrl}/groups/$groupId/leave',
    );
  }

  Future<List<GroupModel>> getUserGroups() async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/groups',
    );
    final groups = response.data['groups'] as List;
    return groups.map((json) => GroupModel.fromJson(json)).toList();
  }
}
