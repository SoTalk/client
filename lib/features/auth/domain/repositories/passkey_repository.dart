import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/passkey_models.dart';

/// Passkey repository interface
abstract class PasskeyRepository {
  /// Begin passkey registration flow
  Future<Either<Failure, RegisterPasskeyBeginResponse>> beginRegistration();

  /// Finish passkey registration with credential response
  Future<Either<Failure, RegisterPasskeyFinishResponse>> finishRegistration(
    Map<String, dynamic> credentialResponse,
  );

  /// Begin passkey authentication flow
  Future<Either<Failure, AuthenticatePasskeyBeginResponse>>
      beginAuthentication();

  /// Finish passkey authentication with assertion response
  Future<Either<Failure, AuthenticatePasskeyFinishResponse>>
      finishAuthentication(
    Map<String, dynamic> assertionResponse,
  );

  /// Get user's registered passkeys
  Future<Either<Failure, List<PasskeyModel>>> getPasskeys();

  /// Delete a passkey by credential ID
  Future<Either<Failure, void>> deletePasskey(String credentialId);
}
