import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/websocket/websocket_client.dart';
import '../../data/datasources/auth_local_datasource.dart';
import '../../domain/usecases/delete_account.dart';
import '../../domain/usecases/generate_wallet.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/logout.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Authentication BLoC
/// Handles all authentication-related business logic
@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GenerateWallet generateWallet;
  final GetCurrentUser getCurrentUser;
  final Logout logout;
  final DeleteAccount deleteAccount;
  final AuthLocalDataSource authLocalDataSource;
  final WebSocketClient webSocketClient;

  AuthBloc({
    required this.generateWallet,
    required this.getCurrentUser,
    required this.logout,
    required this.deleteAccount,
    required this.authLocalDataSource,
    required this.webSocketClient,
  }) : super(const AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<GenerateWalletEvent>(_onGenerateWallet);
    on<LogoutEvent>(_onLogout);
    on<DeleteAccountEvent>(_onDeleteAccount);
    on<RefreshUserEvent>(_onRefreshUser);
    on<ConfirmMnemonicSavedEvent>(_onConfirmMnemonicSaved);
  }

  /// Check if user is already authenticated
  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Checking authentication...'));

    final result = await getCurrentUser();

    await result.fold(
      (failure) async => emit(const Unauthenticated()),
      (user) async {
        emit(Authenticated(user));
        // Connect WebSocket for real-time messaging
        await _connectWebSocket();
      },
    );
  }

  /// Generate new wallet with mnemonic
  Future<void> _onGenerateWallet(
    GenerateWalletEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Generating wallet...'));

    final result = await generateWallet(
      username: event.username,
      referralCode: event.referralCode,
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (data) => emit(WalletGenerated(
        mnemonic: data.mnemonic,
        user: data.user,
      )),
    );
  }

  /// Logout user
  Future<void> _onLogout(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Logging out...'));

    // Disconnect WebSocket first
    await _disconnectWebSocket();

    final result = await logout();

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const LoggedOut()),
    );
  }

  /// Delete account permanently
  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Deleting account...'));

    final result = await deleteAccount();

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AccountDeleted()),
    );
  }

  /// Refresh user data
  Future<void> _onRefreshUser(
    RefreshUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    final result = await getCurrentUser();

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  /// Confirm mnemonic has been saved - transition to authenticated
  Future<void> _onConfirmMnemonicSaved(
    ConfirmMnemonicSavedEvent event,
    Emitter<AuthState> emit,
  ) async {
    // Only transition if currently in WalletGenerated state
    if (state is WalletGenerated) {
      final walletState = state as WalletGenerated;
      emit(Authenticated(walletState.user));
      // Connect WebSocket for real-time messaging
      await _connectWebSocket();
    }
  }

  /// Connect WebSocket for real-time messaging
  Future<void> _connectWebSocket() async {
    try {
      // Get access token
      final accessToken = await authLocalDataSource.getAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        print('🔌 AuthBloc: Connecting WebSocket...');
        await webSocketClient.connect(accessToken);
        print('✅ AuthBloc: WebSocket connection initiated');
      } else {
        print('⚠️ AuthBloc: No access token available for WebSocket');
      }
    } catch (e) {
      print('❌ AuthBloc: Failed to connect WebSocket: $e');
      // Don't block user flow - app works without WebSocket
    }
  }

  /// Disconnect WebSocket
  Future<void> _disconnectWebSocket() async {
    try {
      if (webSocketClient.isConnected) {
        print('🔌 AuthBloc: Disconnecting WebSocket...');
        await webSocketClient.disconnect();
        print('✅ AuthBloc: WebSocket disconnected');
      }
    } catch (e) {
      print('❌ AuthBloc: Failed to disconnect WebSocket: $e');
      // Don't block user flow
    }
  }
}
