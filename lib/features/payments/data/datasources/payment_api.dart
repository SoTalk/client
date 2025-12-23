import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/payment_request_model.dart';
import '../models/payment_send_response_model.dart';

/// Payment API endpoints
@lazySingleton
class PaymentApi {
  final Dio _dio;

  PaymentApi(this._dio);

  /// Create a payment request
  /// POST /api/v1/payments/request
  Future<PaymentRequestModel> createPaymentRequest(
    Map<String, dynamic> body,
  ) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/payments/request',
      data: body,
    );
    return PaymentRequestModel.fromJson(response.data);
  }

  /// Send a payment (prepares unsigned transaction for client-side signing)
  /// POST /api/v1/payments/send
  /// Body: {
  ///   "wallet_id": "...",
  ///   "to_user_id": "...",
  ///   "to_address": "...", // optional
  ///   "amount": 1000000, // lamports
  ///   "token_mint": "...", // optional
  ///   "message": "..." // optional
  /// }
  Future<PaymentSendResponseModel> sendPayment(
    Map<String, dynamic> body,
  ) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/payments/send',
      data: body,
    );
    return PaymentSendResponseModel.fromJson(response.data);
  }

  /// Confirm a payment transaction after signing
  /// POST /api/v1/payments/confirm
  /// Body: {
  ///   "transaction_id": "...",
  ///   "transaction_sig": "..."
  /// }
  Future<Map<String, dynamic>> confirmPayment(
    String transactionId,
    String transactionSignature,
  ) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/payments/confirm',
      data: {
        'transaction_id': transactionId,
        'transaction_sig': transactionSignature,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  /// Accept a payment request
  /// POST /api/v1/payments/{id}/accept
  Future<PaymentRequestModel> acceptPayment(
    String paymentRequestId,
  ) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/payments/$paymentRequestId/accept',
    );
    return PaymentRequestModel.fromJson(response.data);
  }

  /// Reject a payment request
  /// POST /api/v1/payments/{id}/reject
  Future<PaymentRequestModel> rejectPayment(
    String paymentRequestId,
  ) async {
    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/payments/$paymentRequestId/reject',
    );
    return PaymentRequestModel.fromJson(response.data);
  }

  /// Get payment history for a conversation
  /// GET /api/v1/payments/history?conversation_id={id}&limit={limit}&before_id={beforeId}
  Future<List<PaymentRequestModel>> getPaymentHistory(
    String conversationId,
    int limit,
    String? beforeId,
  ) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/payments/history',
      queryParameters: {
        'conversation_id': conversationId,
        'limit': limit,
        if (beforeId != null) 'before_id': beforeId,
      },
    );
    final data = response.data;
    // Backend might return {"payments": [...]} or direct array
    final paymentsList = data is Map<String, dynamic>
        ? (data['payments'] as List?) ?? []
        : (data as List? ?? []);
    return paymentsList
        .map((json) => PaymentRequestModel.fromJson(json))
        .toList();
  }

  /// Get all payment history for current user
  /// GET /api/v1/payments/history/all?limit={limit}&before_id={beforeId}
  Future<List<PaymentRequestModel>> getAllPaymentHistory(
    int limit,
    String? beforeId,
  ) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/payments/history/all',
      queryParameters: {
        'limit': limit,
        if (beforeId != null) 'before_id': beforeId,
      },
    );
    final data = response.data;
    // Backend might return {"payments": [...]} or direct array
    final paymentsList = data is Map<String, dynamic>
        ? (data['payments'] as List?) ?? []
        : (data as List? ?? []);
    return paymentsList
        .map((json) => PaymentRequestModel.fromJson(json))
        .toList();
  }

  /// Get a specific payment request
  /// GET /api/v1/payments/{id}
  Future<PaymentRequestModel> getPaymentRequest(
    String paymentRequestId,
  ) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/payments/$paymentRequestId',
    );
    return PaymentRequestModel.fromJson(response.data);
  }
}
