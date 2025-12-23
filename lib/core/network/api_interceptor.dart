import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import '../constants/storage_keys.dart';

/// API interceptor for handling authentication and token refresh
class ApiInterceptor extends Interceptor {
  final FlutterSecureStorage secureStorage;
  final Dio dio;

  ApiInterceptor({
    required this.secureStorage,
    required this.dio,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add access token to request headers (if available)
    final accessToken = await secureStorage.read(key: StorageKeys.accessToken);

    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers[ApiConstants.headerAuthorization] = 'Bearer $accessToken';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 Unauthorized - Token expired
    if (err.response?.statusCode == 401) {
      // Check if this is not already a token refresh request
      if (!err.requestOptions.path.contains(ApiConstants.authRefresh)) {
        // Attempt to refresh token
        final refreshed = await _refreshToken();

        if (refreshed) {
          // Retry the original request with new token
          try {
            final response = await _retry(err.requestOptions);
            handler.resolve(response);
            return;
          } catch (e) {
            handler.reject(err);
            return;
          }
        } else {
          // Refresh failed, clear tokens and logout user
          await _logout();
          handler.reject(err);
          return;
        }
      }
    }

    handler.next(err);
  }

  /// Refresh access token using refresh token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await secureStorage.read(
        key: StorageKeys.refreshToken,
      );

      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.authRefresh}',
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {
            ApiConstants.headerContentType: 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access_token'] as String;
        await secureStorage.write(
          key: StorageKeys.accessToken,
          value: newAccessToken,
        );
        return true;
      }

      return false;
    } catch (e) {
      print('Token refresh failed: $e');
      return false;
    }
  }

  /// Retry original request with new token
  Future<Response> _retry(RequestOptions requestOptions) async {
    final accessToken = await secureStorage.read(key: StorageKeys.accessToken);

    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        ApiConstants.headerAuthorization: 'Bearer $accessToken',
      },
    );

    return dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  /// Logout user (clear all stored data)
  Future<void> _logout() async {
    await secureStorage.deleteAll();
    // TODO: Navigate to login screen
    // This will be handled by the auth bloc
  }
}
