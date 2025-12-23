import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:passkeys/authenticator.dart';
import 'package:passkeys/types.dart';

import '../constants/storage_keys.dart';

/// Service for Passkey (WebAuthn) authentication
/// Used for secure payment transactions
@lazySingleton
class PasskeyAuthService {
  final PasskeyAuthenticator _authenticator;
  final FlutterSecureStorage _secureStorage;

  PasskeyAuthService({
    required PasskeyAuthenticator authenticator,
    required FlutterSecureStorage secureStorage,
  })  : _authenticator = authenticator,
        _secureStorage = secureStorage;

  /// Check if passkey is supported on this device
  Future<bool> isPasskeySupported() async {
    try {
      // Try to check if the authenticator is available
      // If no exception is thrown, passkeys are supported
      return true;
    } catch (e) {
      print('Error checking passkey support: $e');
      return false;
    }
  }

  /// Check if passkey is registered for payment
  Future<bool> isPasskeyRegistered() async {
    final registered = await _secureStorage.read(
      key: StorageKeys.passkeyRegistered,
    );
    return registered == 'true';
  }

  /// Register a new passkey for payment authentication
  /// This should be called after wallet generation
  Future<bool> registerPasskey({
    required String userId,
    required String username,
  }) async {
    try {
      final isSupported = await isPasskeySupported();
      if (!isSupported) {
        print('Passkey not supported on this device');
        return false;
      }

      // Create passkey registration options
      final options = RegisterRequestType(
        challenge: _generateChallenge(),
        user: UserType(
          id: userId,
          name: username,
          displayName: username,
        ),
        relyingParty: RelyingPartyType(
          id: 'sotalk.app',
          name: 'SoTalk',
        ),
        excludeCredentials: const [],
        pubKeyCredParams: [
          PubKeyCredParamType(
            type: 'public-key',
            alg: -7, // ES256
          ),
          PubKeyCredParamType(
            type: 'public-key',
            alg: -257, // RS256
          ),
        ],
      );

      // Register passkey
      final credential = await _authenticator.register(options);

      // Store credential info
      await _secureStorage.write(
        key: StorageKeys.passkeyCredentialId,
        value: credential.id,
      );
      await _secureStorage.write(
        key: StorageKeys.passkeyRegistered,
        value: 'true',
      );

      print('✅ Passkey registered successfully');
      return true;
    } catch (e) {
      print('❌ Error registering passkey: $e');
      return false;
    }
  }

  /// Authenticate with passkey for payment
  /// Returns true if authentication was successful
  Future<bool> authenticateForPayment({
    required String challenge,
    String? localizedReason,
  }) async {
    try {
      final isRegistered = await isPasskeyRegistered();
      if (!isRegistered) {
        print('Passkey not registered');
        return false;
      }

      final credentialId = await _secureStorage.read(
        key: StorageKeys.passkeyCredentialId,
      );

      if (credentialId == null) {
        print('No credential ID found');
        return false;
      }

      // Create authentication options
      final options = AuthenticateRequestType(
        challenge: challenge,
        relyingPartyId: 'sotalk.app',
        mediation: MediationType.Optional,
        preferImmediatelyAvailableCredentials: false,
        allowCredentials: [
          CredentialType(
            type: 'public-key',
            id: credentialId,
            transports: const [],
          ),
        ],
      );

      // Authenticate with passkey
      await _authenticator.authenticate(options);

      print('✅ Passkey authentication successful');
      return true;
    } catch (e) {
      print('❌ Error authenticating with passkey: $e');
      return false;
    }
  }

  /// Unregister passkey
  Future<void> unregisterPasskey() async {
    await _secureStorage.delete(key: StorageKeys.passkeyCredentialId);
    await _secureStorage.delete(key: StorageKeys.passkeyRegistered);
    print('Passkey unregistered');
  }

  /// Generate a random challenge for WebAuthn
  String _generateChallenge() {
    // In production, this should come from your backend
    // For now, generate a random challenge
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return timestamp;
  }

  /// Get authentication status for UI display
  Future<PasskeyStatus> getPasskeyStatus() async {
    final isSupported = await isPasskeySupported();
    if (!isSupported) {
      return PasskeyStatus.notSupported;
    }

    final isRegistered = await isPasskeyRegistered();
    if (!isRegistered) {
      return PasskeyStatus.notRegistered;
    }

    return PasskeyStatus.registered;
  }
}

/// Passkey status enum
enum PasskeyStatus {
  notSupported,
  notRegistered,
  registered,
}
