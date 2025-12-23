import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../payments/data/models/payment_confirm_response_model.dart';
import '../../../payments/data/models/payment_send_response_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';

/// Wallet API endpoints
@lazySingleton
class WalletApi {
  final Dio _dio;

  WalletApi(this._dio);

  /// Get all wallets for current user
  /// GET /api/v1/wallet
  Future<List<WalletModel>> getWallets() async {
    final response = await _dio.get(ApiConstants.wallet);
    final data = response.data;
    // Backend might return {"wallets": [...]} or direct array
    final walletsList = data is Map<String, dynamic>
        ? (data['wallets'] as List?) ?? []
        : (data as List? ?? []);
    return walletsList.map((json) => WalletModel.fromJson(json)).toList();
  }

  /// Get wallet by ID
  /// GET /api/v1/wallet/{id}
  Future<WalletModel> getWallet(String walletId) async {
    final response = await _dio.get(ApiConstants.walletById(walletId));
    return WalletModel.fromJson(response.data);
  }

  /// Get wallet by address
  /// GET /api/v1/wallet/by-address/{address}
  Future<WalletModel> getWalletByAddress(String address) async {
    final response = await _dio.get('${ApiConstants.wallet}/by-address/$address');
    final data = response.data;
    // Backend returns {\"wallet\": {...}}
    final walletData = data is Map<String, dynamic>
        ? (data['wallet'] ?? data)
        : data;
    return WalletModel.fromJson(walletData);
  }

  /// Refresh wallet balance
  /// POST /api/v1/wallet/{id}/refresh
  Future<WalletModel> refreshWallet(String walletId) async {
    final response = await _dio.post(ApiConstants.walletRefresh(walletId));
    return WalletModel.fromJson(response.data);
  }

  /// Get transactions for a wallet
  /// GET /api/v1/wallet/transactions?wallet_id={id}&limit={limit}&before_id={beforeId}
  Future<List<TransactionModel>> getTransactions({
    required String walletId,
    int limit = 50,
    String? beforeId,
  }) async {
    final response = await _dio.get(
      ApiConstants.walletTransactions,
      queryParameters: {
        'wallet_id': walletId,
        'limit': limit,
        if (beforeId != null) 'before_id': beforeId,
      },
    );
    final data = response.data;
    // Backend might return {"transactions": [...]} or direct array
    final transactionsList = data is Map<String, dynamic>
        ? (data['transactions'] as List?) ?? []
        : (data as List? ?? []);
    return transactionsList
        .map((json) => TransactionModel.fromJson(json))
        .toList();
  }

  /// Get transaction by ID
  /// GET /api/v1/wallet/transactions/{id}
  Future<TransactionModel> getTransaction(String transactionId) async {
    final response =
        await _dio.get('${ApiConstants.walletTransactions}/$transactionId');
    return TransactionModel.fromJson(response.data);
  }

  /// Get transaction by signature
  /// GET /api/v1/wallet/transactions/by-signature/{signature}
  Future<TransactionModel> getTransactionBySignature(String signature) async {
    final response = await _dio.get(
      '${ApiConstants.walletTransactions}/by-signature/$signature',
    );
    final data = response.data;
    // Backend returns {\"transaction\": {...}}
    final transactionData = data is Map<String, dynamic>
        ? (data['transaction'] ?? data)
        : data;
    return TransactionModel.fromJson(transactionData);
  }

  /// Send payment (prepares unsigned transaction)
  /// POST /api/v1/payments/send
  Future<PaymentSendResponseModel> sendPayment({
    required String walletId,
    required String toAddress,
    required int amount,
    String? toUserId,
    String? tokenMint,
    String? message,
  }) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/payments/send',
      data: {
        'wallet_id': walletId,
        'to_address': toAddress,
        'amount': amount,
        if (toUserId != null) 'to_user_id': toUserId,
        if (tokenMint != null) 'token_mint': tokenMint,
        if (message != null) 'message': message,
      },
    );
    return PaymentSendResponseModel.fromJson(response.data);
  }

  /// Confirm payment transaction after signing
  /// POST /api/v1/payments/confirm
  Future<PaymentConfirmResponseModel> confirmPayment({
    required String transactionId,
    required String transactionSignature,
  }) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/payments/confirm',
      data: {
        'transaction_id': transactionId,
        'transaction_sig': transactionSignature,
      },
    );
    return PaymentConfirmResponseModel.fromJson(response.data);
  }
}
