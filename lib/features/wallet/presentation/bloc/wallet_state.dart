import 'package:equatable/equatable.dart';

import '../../domain/entities/transaction.dart';
import '../../domain/entities/wallet.dart';

/// Wallet states
abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class WalletInitial extends WalletState {
  const WalletInitial();
}

/// Loading wallets
class WalletLoading extends WalletState {
  final String? message;

  const WalletLoading({this.message});

  @override
  List<Object?> get props => [message];
}

/// Wallets loaded successfully
class WalletsLoaded extends WalletState {
  final List<Wallet> wallets;
  final Wallet? defaultWallet;
  final List<Transaction> recentTransactions;
  final bool isLoadingTransactions;

  const WalletsLoaded({
    required this.wallets,
    this.defaultWallet,
    this.recentTransactions = const [],
    this.isLoadingTransactions = false,
  });

  @override
  List<Object?> get props => [wallets, defaultWallet, recentTransactions, isLoadingTransactions];

  WalletsLoaded copyWith({
    List<Wallet>? wallets,
    Wallet? defaultWallet,
    List<Transaction>? recentTransactions,
    bool? isLoadingTransactions,
  }) {
    return WalletsLoaded(
      wallets: wallets ?? this.wallets,
      defaultWallet: defaultWallet ?? this.defaultWallet,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      isLoadingTransactions: isLoadingTransactions ?? this.isLoadingTransactions,
    );
  }
}

/// Error loading wallets
class WalletError extends WalletState {
  final String message;

  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Loading transactions
class TransactionsLoading extends WalletState {
  final String walletId;

  const TransactionsLoading(this.walletId);

  @override
  List<Object?> get props => [walletId];
}

/// Transactions loaded successfully
class TransactionsLoaded extends WalletState {
  final String walletId;
  final List<Transaction> transactions;
  final bool hasMore;

  const TransactionsLoaded({
    required this.walletId,
    required this.transactions,
    this.hasMore = true,
  });

  @override
  List<Object?> get props => [walletId, transactions, hasMore];
}

/// Error loading transactions
class TransactionsError extends WalletState {
  final String walletId;
  final String message;

  const TransactionsError({
    required this.walletId,
    required this.message,
  });

  @override
  List<Object?> get props => [walletId, message];
}

/// Wallet refreshing
class WalletRefreshing extends WalletState {
  final String walletId;
  final List<Wallet> wallets;

  const WalletRefreshing({
    required this.walletId,
    required this.wallets,
  });

  @override
  List<Object?> get props => [walletId, wallets];
}
