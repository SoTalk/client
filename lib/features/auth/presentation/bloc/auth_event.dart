import 'package:equatable/equatable.dart';

/// Authentication events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Check if user is authenticated on app start
class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
}

/// Generate new wallet
class GenerateWalletEvent extends AuthEvent {
  final String username;
  final String? referralCode;

  const GenerateWalletEvent({
    required this.username,
    this.referralCode,
  });

  @override
  List<Object?> get props => [username, referralCode];
}

/// Logout user
class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}

/// Delete account permanently
class DeleteAccountEvent extends AuthEvent {
  const DeleteAccountEvent();
}

/// Refresh user data
class RefreshUserEvent extends AuthEvent {
  const RefreshUserEvent();
}

/// Confirm mnemonic has been saved - transition to authenticated
class ConfirmMnemonicSavedEvent extends AuthEvent {
  const ConfirmMnemonicSavedEvent();
}
