import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/passkey_models.dart';

/// Passkey API endpoints
@lazySingleton
class PasskeyApi {
  final Dio _dio;

  PasskeyApi(this._dio);

  /// Begin passkey registration
  /// POST /api/v1/passkey/register/begin
  Future<RegisterPasskeyBeginResponse> registerBegin() async {
    final response = await _dio.post(ApiConstants.passkeyRegisterBegin);
    return RegisterPasskeyBeginResponse.fromJson(response.data);
  }

  /// Finish passkey registration
  /// POST /api/v1/passkey/register/finish
  Future<RegisterPasskeyFinishResponse> registerFinish(
    RegisterPasskeyFinishRequest request,
  ) async {
    final response = await _dio.post(
      ApiConstants.passkeyRegisterFinish,
      data: request.toJson(),
    );
    return RegisterPasskeyFinishResponse.fromJson(response.data);
  }

  /// Begin passkey authentication
  /// POST /api/v1/passkey/authenticate/begin
  Future<AuthenticatePasskeyBeginResponse> authenticateBegin() async {
    final response = await _dio.post(ApiConstants.passkeyAuthenticateBegin);
    return AuthenticatePasskeyBeginResponse.fromJson(response.data);
  }

  /// Finish passkey authentication
  /// POST /api/v1/passkey/authenticate/finish
  Future<AuthenticatePasskeyFinishResponse> authenticateFinish(
    AuthenticatePasskeyFinishRequest request,
  ) async {
    final response = await _dio.post(
      ApiConstants.passkeyAuthenticateFinish,
      data: request.toJson(),
    );
    return AuthenticatePasskeyFinishResponse.fromJson(response.data);
  }

  /// Get user's passkeys
  /// GET /api/v1/passkey
  Future<GetPasskeysResponse> getPasskeys() async {
    final response = await _dio.get(ApiConstants.passkeys);
    return GetPasskeysResponse.fromJson(response.data);
  }

  /// Delete a passkey
  /// DELETE /api/v1/passkey/:credentialId
  Future<void> deletePasskey(String credentialId) async {
    await _dio.delete(ApiConstants.passkeyById(credentialId));
  }
}
