import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/user_profile_model.dart';
import '../models/user_preferences_model.dart';

/// User API endpoints
@lazySingleton
class UserApi {
  final Dio _dio;

  UserApi(this._dio);

  /// Get user profile
  /// GET /api/v1/users/profile
  Future<UserProfileModel> getProfile() async {
    final response = await _dio.get(ApiConstants.userProfile);
    return UserProfileModel.fromJson(response.data);
  }

  /// Update user profile
  /// PUT /api/v1/users/profile
  Future<UserProfileModel> updateProfile(Map<String, dynamic> body) async {
    final response = await _dio.put(
      ApiConstants.userProfile,
      data: body,
    );
    return UserProfileModel.fromJson(response.data);
  }

  /// Get user preferences
  /// GET /api/v1/users/preferences
  Future<UserPreferencesModel> getPreferences() async {
    final response = await _dio.get(ApiConstants.userPreferences);
    return UserPreferencesModel.fromJson(response.data);
  }

  /// Update user preferences
  /// PUT /api/v1/users/preferences
  Future<UserPreferencesModel> updatePreferences(Map<String, dynamic> body) async {
    final response = await _dio.put(
      ApiConstants.userPreferences,
      data: body,
    );
    return UserPreferencesModel.fromJson(response.data);
  }

  /// Get user by ID
  /// GET /api/v1/users/:id
  Future<UserProfileModel> getUserById(String userId) async {
    final response = await _dio.get('${ApiConstants.usersBase}/$userId');
    return UserProfileModel.fromJson(response.data);
  }

  /// Check if wallet address exists
  /// POST /api/v1/users/check-wallet
  Future<Map<String, dynamic>> checkWalletExists(String walletAddress) async {
    final response = await _dio.post(
      '${ApiConstants.usersBase}/check-wallet',
      data: {'wallet_address': walletAddress},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Send invitation to wallet address
  /// POST /api/v1/invitations
  Future<Map<String, dynamic>> sendInvitation({
    required String walletAddress,
    required String email,
  }) async {
    final response = await _dio.post(
      ApiConstants.invitations,
      data: {
        'wallet_address': walletAddress,
        'email': email,
      },
    );
    return response.data as Map<String, dynamic>;
  }
}
