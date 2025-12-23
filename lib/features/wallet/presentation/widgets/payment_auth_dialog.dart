import 'package:flutter/material.dart';
import 'package:compact_dialog/compact_dialog.dart';
import 'package:compact_toast/compact_toast.dart';

import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/security/passkey_auth_service.dart';
import '../../../../injection.dart';

/// Dialog for authenticating payment with biometric or passkey
class PaymentAuthDialog {
  /// Show authentication dialog for payment
  /// Returns true if authentication was successful
  static Future<bool> show({
    required BuildContext context,
    required String amount,
    required String recipient,
    String? challenge, // WebAuthn challenge from backend
  }) async {
    final biometricService = getIt<BiometricAuthService>();
    final passkeyService = getIt<PasskeyAuthService>();

    // Check available authentication methods
    final biometricEnabled = await biometricService.isBiometricEnabled();
    final passkeyStatus = await passkeyService.getPasskeyStatus();

    // If passkey is available, prefer it
    if (passkeyStatus == PasskeyStatus.registered) {
      return await _authenticateWithPasskey(
        context: context,
        passkeyService: passkeyService,
        amount: amount,
        recipient: recipient,
        challenge: challenge ?? _generateChallenge(),
      );
    }

    // Fall back to biometric
    if (biometricEnabled) {
      return await _authenticateWithBiometric(
        context: context,
        biometricService: biometricService,
        amount: amount,
        recipient: recipient,
      );
    }

    // No authentication methods available, show warning
    if (context.mounted) {
      CompactToast.error(
        context,
        message: 'Please enable biometric or passkey authentication for payments',
      );
    }
    return false;
  }

  /// Authenticate with passkey
  static Future<bool> _authenticateWithPasskey({
    required BuildContext context,
    required PasskeyAuthService passkeyService,
    required String amount,
    required String recipient,
    required String challenge,
  }) async {
    // Show confirmation dialog first
    final confirmed = await _showPaymentConfirmation(
      context: context,
      amount: amount,
      recipient: recipient,
      authMethod: 'Passkey',
    );

    if (!confirmed) return false;

    // Authenticate with passkey
    try {
      final authenticated = await passkeyService.authenticateForPayment(
        challenge: challenge,
        localizedReason: 'Authenticate to send $amount SOL',
      );

      if (authenticated) {
        if (context.mounted) {
          CompactToast.success(
            context,
            message: 'Payment authenticated successfully',
          );
        }
        return true;
      } else {
        if (context.mounted) {
          CompactToast.error(
            context,
            message: 'Passkey authentication failed',
          );
        }
        return false;
      }
    } catch (e) {
      if (context.mounted) {
        CompactToast.error(
          context,
          message: 'Error during authentication: $e',
        );
      }
      return false;
    }
  }

  /// Authenticate with biometric
  static Future<bool> _authenticateWithBiometric({
    required BuildContext context,
    required BiometricAuthService biometricService,
    required String amount,
    required String recipient,
  }) async {
    // Get biometric type name
    final biometricName = await biometricService.getBiometricTypeName();

    // Show confirmation dialog first
    final confirmed = await _showPaymentConfirmation(
      context: context,
      amount: amount,
      recipient: recipient,
      authMethod: biometricName,
    );

    if (!confirmed) return false;

    // Authenticate with biometric
    try {
      final authenticated = await biometricService.authenticate(
        localizedReason: 'Authenticate to send $amount SOL to $recipient',
      );

      if (authenticated) {
        if (context.mounted) {
          CompactToast.success(
            context,
            message: 'Payment authenticated successfully',
          );
        }
        return true;
      } else {
        if (context.mounted) {
          CompactToast.error(
            context,
            message: '$biometricName authentication failed',
          );
        }
        return false;
      }
    } catch (e) {
      if (context.mounted) {
        CompactToast.error(
          context,
          message: 'Error during authentication: $e',
        );
      }
      return false;
    }
  }

  /// Show payment confirmation dialog
  static Future<bool> _showPaymentConfirmation({
    required BuildContext context,
    required String amount,
    required String recipient,
    required String authMethod,
  }) async {
    bool confirmed = false;

    await CompactDialog.showDestructive(
      context: context,
      title: 'Confirm Payment',
      description:
          'You are about to send:\n\n'
          '💰 Amount: $amount SOL\n'
          '📤 To: $recipient\n\n'
          'Use $authMethod to confirm this transaction.',
      primaryButtonText: 'Authenticate',
      secondaryButtonText: 'Cancel',
      onConfirm: () {
        confirmed = true;
      },
    );

    return confirmed;
  }

  /// Generate challenge (in production, get this from backend)
  static String _generateChallenge() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
