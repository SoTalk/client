import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

/// Authentication API endpoints
@lazySingleton
class AuthApi {
  final Dio _dio;

  AuthApi(this._dio);

  /// Generate new wallet
  /// POST /api/v1/auth/register
  /// body: {username: String, referral_code: String? (optional)}
  Future<AuthResponseModel> generateWallet(Map<String, dynamic> body) async {
    final response = await _dio.post(
      ApiConstants.authRegister,
      data: body,
    );
    return AuthResponseModel.fromJson(response.data);
  }

  /// Request challenge for wallet authentication
  /// POST /api/v1/auth/challenge
  Future<Map<String, dynamic>> requestChallenge(
      Map<String, dynamic> body) async {
    final response = await _dio.post(
      ApiConstants.authChallenge,
      data: body,
    );
    return response.data as Map<String, dynamic>;
  }

  /// Verify signed challenge
  /// POST /api/v1/auth/verify
  Future<AuthResponseModel> verifySignature(Map<String, dynamic> body) async {
    final response = await _dio.post(
      ApiConstants.authVerify,
      data: body,
    );
    return AuthResponseModel.fromJson(response.data);
  }

  /// Get current authenticated user
  /// GET /api/v1/auth/me
  Future<UserModel> getCurrentUser() async {
    final response = await _dio.get(ApiConstants.authMe);
    return UserModel.fromJson(response.data);
  }

  /// Refresh access token
  /// POST /api/v1/auth/refresh
  Future<AuthResponseModel> refreshToken(Map<String, dynamic> body) async {
    final response = await _dio.post(
      ApiConstants.authRefresh,
      data: body,
    );
    return AuthResponseModel.fromJson(response.data);
  }

  /// Logout user
  /// POST /api/v1/auth/logout
  Future<void> logout() async {
    await _dio.post(ApiConstants.authLogout);
  }

  /// Delete account permanently
  /// DELETE /api/v1/auth/account
  Future<void> deleteAccount() async {
    await _dio.delete(ApiConstants.authDeleteAccount);
  }
}
