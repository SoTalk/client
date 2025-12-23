import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/storage_keys.dart';
import '../models/user_model.dart';

/// Local data source for authentication
/// Handles secure token storage and user caching
@lazySingleton
class AuthLocalDataSource {
  final FlutterSecureStorage secureStorage;
  final Box userBox;

  AuthLocalDataSource({
    required this.secureStorage,
    @Named(StorageKeys.userBox) required this.userBox,
  });

  /// Save access token to secure storage
  Future<void> saveAccessToken(String token) async {
    await secureStorage.write(
      key: StorageKeys.accessToken,
      value: token,
    );
  }

  /// Get access token from secure storage
  Future<String?> getAccessToken() async {
    return await secureStorage.read(key: StorageKeys.accessToken);
  }

  /// Save refresh token to secure storage
  Future<void> saveRefreshToken(String token) async {
    await secureStorage.write(
      key: StorageKeys.refreshToken,
      value: token,
    );
  }

  /// Get refresh token from secure storage
  Future<String?> getRefreshToken() async {
    return await secureStorage.read(key: StorageKeys.refreshToken);
  }

  /// Save user ID
  Future<void> saveUserId(String userId) async {
    await secureStorage.write(
      key: StorageKeys.userId,
      value: userId,
    );
  }

  /// Get user ID
  Future<String?> getUserId() async {
    return await secureStorage.read(key: StorageKeys.userId);
  }

  /// Save wallet address
  Future<void> saveWalletAddress(String address) async {
    await secureStorage.write(
      key: StorageKeys.walletAddress,
      value: address,
    );
  }

  /// Get wallet address
  Future<String?> getWalletAddress() async {
    return await secureStorage.read(key: StorageKeys.walletAddress);
  }

  /// Cache user data in Hive
  Future<void> cacheUser(UserModel user) async {
    await userBox.put('current_user', user.toJson());
  }

  /// Get cached user from Hive
  UserModel? getCachedUser() {
    final json = userBox.get('current_user');
    if (json == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(json));
  }

  /// Check if user is authenticated (has valid access token)
  Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear all authentication data
  Future<void> clearAll() async {
    await secureStorage.delete(key: StorageKeys.accessToken);
    await secureStorage.delete(key: StorageKeys.refreshToken);
    await secureStorage.delete(key: StorageKeys.userId);
    await secureStorage.delete(key: StorageKeys.walletAddress);
    await userBox.delete('current_user');
  }
}
