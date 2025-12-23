import 'package:equatable/equatable.dart';

/// Wallet events
abstract class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => [];
}

/// Load wallets event
class LoadWalletsEvent extends WalletEvent {
  const LoadWalletsEvent();
}

/// Refresh wallets event
class RefreshWalletsEvent extends WalletEvent {
  const RefreshWalletsEvent();
}

/// Refresh specific wallet event
class RefreshWalletEvent extends WalletEvent {
  final String walletId;

  const RefreshWalletEvent(this.walletId);

  @override
  List<Object?> get props => [walletId];
}

/// Load transactions event
class LoadTransactionsEvent extends WalletEvent {
  final String walletId;
  final int limit;
  final String? beforeId;

  const LoadTransactionsEvent({
    required this.walletId,
    this.limit = 50,
    this.beforeId,
  });

  @override
  List<Object?> get props => [walletId, limit, beforeId];
}

/// Refresh transactions event
class RefreshTransactionsEvent extends WalletEvent {
  final String walletId;

  const RefreshTransactionsEvent(this.walletId);

  @override
  List<Object?> get props => [walletId];
}
