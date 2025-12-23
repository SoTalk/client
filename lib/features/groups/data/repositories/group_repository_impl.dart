import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/group.dart';
import '../../domain/entities/group_member.dart';
import '../../domain/entities/group_settings.dart';
import '../../domain/repositories/group_repository.dart';
import '../datasources/group_api.dart';

@LazySingleton(as: GroupRepository)
class GroupRepositoryImpl implements GroupRepository {
  final GroupApi api;

  GroupRepositoryImpl(this.api);

  @override
  Future<Either<Failure, Group>> createGroup({
    required String name,
    String? description,
    String? avatar,
    int maxMembers = 256,
    GroupSettings? settings,
  }) async {
    try {
      final body = {
        'name': name,
        if (description != null) 'description': description,
        if (avatar != null) 'avatar': avatar,
        'max_members': maxMembers,
        if (settings != null) 'settings': settings.toJson(),
      };

      final model = await api.createGroup(body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, Group>> getGroupDetails(String groupId) async {
    try {
      final model = await api.getGroupDetails(groupId);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, Group>> updateGroup({
    required String groupId,
    String? name,
    String? description,
    String? avatar,
    int? maxMembers,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (description != null) body['description'] = description;
      if (avatar != null) body['avatar'] = avatar;
      if (maxMembers != null) body['max_members'] = maxMembers;

      final model = await api.updateGroup(groupId, body);
      return Right(model.toEntity());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteGroup(String groupId) async {
    try {
      await api.deleteGroup(groupId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> addMember({
    required String groupId,
    required String userId,
    MemberRole role = MemberRole.member,
  }) async {
    try {
      final body = {
        'user_id': userId,
        'role': role.name,
      };
      await api.addMember(groupId, body);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> removeMember({
    required String groupId,
    required String userId,
  }) async {
    try {
      await api.removeMember(groupId, userId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<GroupMember>>> getGroupMembers(
    String groupId,
  ) async {
    try {
      final models = await api.getGroupMembers(groupId);
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> updateMemberRole({
    required String groupId,
    required String userId,
    required MemberRole role,
  }) async {
    try {
      await api.updateMemberRole(groupId, userId, role);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> updateGroupSettings({
    required String groupId,
    required GroupSettings settings,
  }) async {
    try {
      await api.updateGroupSettings(groupId, settings.toJson());
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, void>> leaveGroup(String groupId) async {
    try {
      await api.leaveGroup(groupId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<Group>>> getUserGroups() async {
    try {
      final models = await api.getUserGroups();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DioException catch (e) {
      return Left(_handleError(e));
    }
  }

  Failure _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      // Handle both String and Map response data
      final message = data is Map<String, dynamic>
          ? (data['message'] ?? 'An error occurred')
          : (data?.toString() ?? 'An error occurred');

      if (statusCode == 401) {
        return const AuthFailure('Unauthorized');
      } else if (statusCode == 404) {
        return ServerFailure(message);
      } else if (statusCode! >= 500) {
        return const ServerFailure('Server error');
      }

      return ServerFailure(message);
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const NetworkFailure('Connection timeout');
    }

    return const NetworkFailure('Network error');
  }
}
