import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/privacy_settings.dart';
import '../models/blocked_user_model.dart';
import '../models/privacy_settings_model.dart';

@lazySingleton
class PrivacyApi {
  final Dio _dio;

  PrivacyApi(this._dio);

  Future<PrivacySettingsModel> getPrivacySettings() async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/privacy/settings',
    );
    return PrivacySettingsModel.fromJson(response.data);
  }

  Future<PrivacySettingsModel> updatePrivacySettings(
    Map<String, dynamic> body,
  ) async {
    final response = await _dio.put(
      '${ApiConstants.apiBaseUrl}/privacy/settings',
      data: body,
    );
    return PrivacySettingsModel.fromJson(response.data);
  }

  Future<void> blockUser(String userId) async {
    await _dio.post(
      '${ApiConstants.apiBaseUrl}/privacy/block',
      data: {'user_id': userId},
    );
  }

  Future<void> unblockUser(String userId) async {
    await _dio.delete(
      '${ApiConstants.apiBaseUrl}/privacy/block/$userId',
    );
  }

  Future<List<BlockedUserModel>> getBlockedUsers() async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/privacy/blocked',
    );
    final data = response.data;
    final blockedUsers = data is Map ? data['blocked_users'] : data;
    return (blockedUsers as List)
        .map((json) => BlockedUserModel.fromJson(json))
        .toList();
  }

  Future<bool> isUserBlocked(String userId) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/privacy/blocked/$userId',
    );
    return response.data['is_blocked'] ?? false;
  }
}
