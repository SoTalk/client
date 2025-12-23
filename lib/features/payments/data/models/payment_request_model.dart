import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/payment_request.dart';

part 'payment_request_model.g.dart';

/// Payment request data model for API responses
@JsonSerializable()
class PaymentRequestModel {
  final String id;
  @JsonKey(name: 'conversation_id')
  final String conversationId;
  @JsonKey(name: 'message_id')
  final String? messageId;
  @JsonKey(name: 'from_user_id')
  final String fromUserId;
  @JsonKey(name: 'to_user_id')
  final String toUserId;
  final int amount;
  @JsonKey(name: 'token_mint')
  final String? tokenMint;
  final String message;
  final String status;
  @JsonKey(name: 'transaction_sig')
  final String? transactionSignature;
  @JsonKey(name: 'expires_at')
  final DateTime? expiresAt;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  PaymentRequestModel({
    required this.id,
    required this.conversationId,
    this.messageId,
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    this.tokenMint,
    required this.message,
    required this.status,
    this.transactionSignature,
    this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentRequestModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentRequestModelToJson(this);

  // Convert to domain entity
  PaymentRequest toEntity() {
    return PaymentRequest(
      id: id,
      conversationId: conversationId,
      messageId: messageId,
      fromUserId: fromUserId,
      toUserId: toUserId,
      amount: amount,
      tokenMint: tokenMint,
      message: message,
      status: _parsePaymentStatus(status),
      transactionSignature: transactionSignature,
      expiresAt: expiresAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Convert from domain entity
  factory PaymentRequestModel.fromEntity(PaymentRequest payment) {
    return PaymentRequestModel(
      id: payment.id,
      conversationId: payment.conversationId,
      messageId: payment.messageId,
      fromUserId: payment.fromUserId,
      toUserId: payment.toUserId,
      amount: payment.amount,
      tokenMint: payment.tokenMint,
      message: payment.message,
      status: payment.status.name,
      transactionSignature: payment.transactionSignature,
      expiresAt: payment.expiresAt,
      createdAt: payment.createdAt,
      updatedAt: payment.updatedAt,
    );
  }

  static PaymentStatus _parsePaymentStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return PaymentStatus.pending;
      case 'accepted':
        return PaymentStatus.accepted;
      case 'rejected':
        return PaymentStatus.rejected;
      case 'expired':
        return PaymentStatus.expired;
      case 'completed':
        return PaymentStatus.completed;
      case 'failed':
        return PaymentStatus.failed;
      default:
        return PaymentStatus.pending;
    }
  }
}
