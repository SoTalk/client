import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

/// Authentication states
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state - checking authentication
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// User is authenticated
class Authenticated extends AuthState {
  final User user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// User is not authenticated
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Loading state (during auth operations)
class AuthLoading extends AuthState {
  final String? message;

  const AuthLoading({this.message});

  @override
  List<Object?> get props => [message];
}

/// Wallet generated successfully - showing mnemonic ONCE
/// User MUST save this mnemonic phrase
class WalletGenerated extends AuthState {
  final String mnemonic;
  final User user;

  const WalletGenerated({required this.mnemonic, required this.user});

  @override
  List<Object?> get props => [mnemonic, user];
}

/// Authentication error
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Logout success
class LoggedOut extends AuthState {
  const LoggedOut();
}

/// Account deleted successfully
class AccountDeleted extends AuthState {
  const AccountDeleted();
}
