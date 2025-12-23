import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/features/wallet/domain/entities/wallet.dart';

import '../../domain/usecases/get_transactions.dart';
import '../../domain/usecases/get_wallets.dart';
import '../../domain/usecases/refresh_wallet.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

@injectable
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWallets getWallets;
  final GetTransactions getTransactions;
  final RefreshWallet refreshWallet;

  WalletBloc({
    required this.getWallets,
    required this.getTransactions,
    required this.refreshWallet,
  }) : super(const WalletInitial()) {
    on<LoadWalletsEvent>(_onLoadWallets);
    on<RefreshWalletsEvent>(_onRefreshWallets);
    on<RefreshWalletEvent>(_onRefreshWallet);
    on<LoadTransactionsEvent>(_onLoadTransactions);
    on<RefreshTransactionsEvent>(_onRefreshTransactions);
  }

  Future<void> _onLoadWallets(
    LoadWalletsEvent event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading(message: 'Loading wallets...'));

    final result = await getWallets();

    await result.fold(
      (failure) async => emit(WalletError(failure.message)),
      (wallets) async {
        // Find default wallet
        Wallet? defaultWallet;
        if (wallets.isNotEmpty) {
          try {
            defaultWallet = wallets.firstWhere((w) => w.isDefault);
          } catch (_) {
            // If no default wallet found, use the first one
            defaultWallet = wallets.first;
          }
        }

        // Emit loaded state first
        emit(WalletsLoaded(
          wallets: wallets,
          defaultWallet: defaultWallet,
          isLoadingTransactions: true,
        ));

        // Auto-refresh balance for default wallet
        if (defaultWallet != null) {
          final refreshResult = await refreshWallet(walletId: defaultWallet.id);
          refreshResult.fold(
            (failure) {
              // Silently ignore refresh errors - user can manually refresh
            },
            (refreshedWallet) {
              // Update the wallet in the list
              final updatedWallets = wallets.map((w) {
                return w.id == refreshedWallet.id ? refreshedWallet : w;
              }).toList();

              emit(WalletsLoaded(
                wallets: updatedWallets,
                defaultWallet: refreshedWallet,
                isLoadingTransactions: true,
              ));
            },
          );

          // Load recent transactions for default wallet
          final transactionsResult = await getTransactions(
            walletId: defaultWallet.id,
            limit: 5, // Only load 5 most recent transactions
          );

          transactionsResult.fold(
            (failure) {
              // Silently ignore transaction load errors
              final currentState = state;
              if (currentState is WalletsLoaded) {
                emit(currentState.copyWith(isLoadingTransactions: false));
              }
            },
            (transactions) {
              final currentState = state;
              if (currentState is WalletsLoaded) {
                emit(currentState.copyWith(
                  recentTransactions: transactions,
                  isLoadingTransactions: false,
                ));
              }
            },
          );
        }
      },
    );
  }

  Future<void> _onRefreshWallets(
    RefreshWalletsEvent event,
    Emitter<WalletState> emit,
  ) async {
    // Keep current wallets in state while refreshing
    final currentState = state;
    if (currentState is WalletsLoaded) {
      emit(WalletRefreshing(
        walletId: '',
        wallets: currentState.wallets,
      ));
    } else {
      emit(const WalletLoading(message: 'Refreshing wallets...'));
    }

    final result = await getWallets();

    await result.fold(
      (failure) async => emit(WalletError(failure.message)),
      (wallets) async {
        // Refresh balance for all wallets
        final refreshedWallets = <Wallet>[];

        for (final wallet in wallets) {
          final refreshResult = await refreshWallet(walletId: wallet.id);
          refreshResult.fold(
            (failure) {
              // If refresh fails, keep the existing wallet
              refreshedWallets.add(wallet);
            },
            (refreshedWallet) {
              refreshedWallets.add(refreshedWallet);
            },
          );
        }

        Wallet? defaultWallet;
        if (refreshedWallets.isNotEmpty) {
          try {
            defaultWallet = refreshedWallets.firstWhere((w) => w.isDefault);
          } catch (_) {
            defaultWallet = refreshedWallets.first;
          }
        }

        emit(WalletsLoaded(
          wallets: refreshedWallets,
          defaultWallet: defaultWallet,
          isLoadingTransactions: true,
        ));

        // Load recent transactions for default wallet
        if (defaultWallet != null) {
          final transactionsResult = await getTransactions(
            walletId: defaultWallet.id,
            limit: 5, // Only load 5 most recent transactions
          );

          transactionsResult.fold(
            (failure) {
              // Silently ignore transaction load errors
              final currentState = state;
              if (currentState is WalletsLoaded) {
                emit(currentState.copyWith(isLoadingTransactions: false));
              }
            },
            (transactions) {
              final currentState = state;
              if (currentState is WalletsLoaded) {
                emit(currentState.copyWith(
                  recentTransactions: transactions,
                  isLoadingTransactions: false,
                ));
              }
            },
          );
        }
      },
    );
  }

  Future<void> _onRefreshWallet(
    RefreshWalletEvent event,
    Emitter<WalletState> emit,
  ) async {
    final currentState = state;
    if (currentState is WalletsLoaded) {
      emit(WalletRefreshing(
        walletId: event.walletId,
        wallets: currentState.wallets,
      ));
    }

    final result = await refreshWallet(walletId: event.walletId);

    result.fold(
      (failure) => emit(WalletError(failure.message)),
      (refreshedWallet) {
        // Update the wallet in the list
        if (currentState is WalletsLoaded) {
          final updatedWallets = currentState.wallets.map((w) {
            return w.id == refreshedWallet.id ? refreshedWallet : w;
          }).toList();

          Wallet? defaultWallet;
          if (updatedWallets.isNotEmpty) {
            try {
              defaultWallet = updatedWallets.firstWhere((w) => w.isDefault);
            } catch (_) {
              defaultWallet = updatedWallets.first;
            }
          }

          emit(WalletsLoaded(
            wallets: updatedWallets,
            defaultWallet: defaultWallet,
          ));
        } else {
          // If not in WalletsLoaded state, just reload all wallets
          add(const LoadWalletsEvent());
        }
      },
    );
  }

  Future<void> _onLoadTransactions(
    LoadTransactionsEvent event,
    Emitter<WalletState> emit,
  ) async {
    emit(TransactionsLoading(event.walletId));

    final result = await getTransactions(
      walletId: event.walletId,
      limit: event.limit,
      beforeId: event.beforeId,
    );

    result.fold(
      (failure) => emit(TransactionsError(
        walletId: event.walletId,
        message: failure.message,
      )),
      (transactions) => emit(TransactionsLoaded(
        walletId: event.walletId,
        transactions: transactions,
        hasMore: transactions.length >= event.limit,
      )),
    );
  }

  Future<void> _onRefreshTransactions(
    RefreshTransactionsEvent event,
    Emitter<WalletState> emit,
  ) async {
    emit(TransactionsLoading(event.walletId));

    final result = await getTransactions(
      walletId: event.walletId,
      limit: 50,
    );

    result.fold(
      (failure) => emit(TransactionsError(
        walletId: event.walletId,
        message: failure.message,
      )),
      (transactions) => emit(TransactionsLoaded(
        walletId: event.walletId,
        transactions: transactions,
        hasMore: transactions.length >= 50,
      )),
    );
  }
}
