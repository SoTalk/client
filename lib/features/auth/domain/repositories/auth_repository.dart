import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user.dart';

/// Authentication repository interface
/// Defines contract for auth operations
abstract class AuthRepository {
  /// Generate new wallet with mnemonic phrase
  /// Returns User entity, mnemonic (SHOWN ONCE!), and stores tokens
  Future<Either<Failure, ({User user, String mnemonic})>> generateWallet({
    required String username,
    String? referralCode,
  });

  /// Get currently logged in user
  /// Returns cached user or fetches from API
  Future<Either<Failure, User>> getCurrentUser();

  /// Refresh access token using refresh token
  Future<Either<Failure, String>> refreshToken(String refreshToken);

  /// Logout user
  /// Clears all stored tokens and user data
  Future<Either<Failure, void>> logout();

  /// Delete account permanently
  /// Removes user account and all associated data from backend
  /// Also clears all stored tokens and user data locally
  Future<Either<Failure, void>> deleteAccount();

  /// Check if user is authenticated
  /// Returns true if valid access token exists
  Future<bool> isAuthenticated();

  /// Get stored access token
  Future<String?> getAccessToken();

  /// Get stored refresh token
  Future<String?> getRefreshToken();
}
