import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_profile.dart';
import '../entities/user_preferences.dart';

/// User repository interface
/// Defines contract for user profile and preferences operations
abstract class UserRepository {
  /// Get current user profile
  Future<Either<Failure, UserProfile>> getProfile();

  /// Update user profile
  /// Returns updated profile entity
  Future<Either<Failure, UserProfile>> updateProfile({
    String? username,
    String? displayName,
    String? avatar,
    String? bio,
  });

  /// Get user preferences (language, theme)
  Future<Either<Failure, UserPreferences>> getPreferences();

  /// Update user preferences
  /// Returns updated preferences entity
  Future<Either<Failure, UserPreferences>> updatePreferences({
    String? language,
    String? theme,
  });

  /// Get user by ID
  Future<Either<Failure, UserProfile>> getUserById(String userId);

  /// Check if wallet address exists
  Future<Either<Failure, Map<String, dynamic>>> checkWalletExists(
    String walletAddress,
  );

  /// Send invitation to wallet address via email
  Future<Either<Failure, Map<String, dynamic>>> sendInvitation({
    required String walletAddress,
    required String email,
  });
}
