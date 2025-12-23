import 'package:json_annotation/json_annotation.dart';

import '../../../wallet/domain/entities/payment_send_response.dart';

part 'payment_send_response_model.g.dart';

/// Payment send response model matching backend PaymentSendResponse
@JsonSerializable()
class PaymentSendResponseModel {
  @JsonKey(name: 'transaction_id')
  final String transactionId;

  @JsonKey(name: 'unsigned_tx')
  final String unsignedTx;

  @JsonKey(name: 'transaction_sig')
  final String? transactionSig;

  @JsonKey(name: 'from_address')
  final String fromAddress;

  @JsonKey(name: 'to_address')
  final String toAddress;

  final int amount;

  @JsonKey(name: 'token_mint')
  final String? tokenMint;

  final String status;
  final String message;

  @JsonKey(name: 'estimated_fee')
  final int estimatedFee;

  PaymentSendResponseModel({
    required this.transactionId,
    required this.unsignedTx,
    this.transactionSig,
    required this.fromAddress,
    required this.toAddress,
    required this.amount,
    this.tokenMint,
    required this.status,
    required this.message,
    required this.estimatedFee,
  });

  factory PaymentSendResponseModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentSendResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentSendResponseModelToJson(this);

  /// Convert model to domain entity
  PaymentSendResponse toEntity() {
    return PaymentSendResponse(
      transactionId: transactionId,
      unsignedTx: unsignedTx,
      transactionSig: transactionSig,
      fromAddress: fromAddress,
      toAddress: toAddress,
      amount: amount,
      tokenMint: tokenMint,
      status: status,
      message: message,
      estimatedFee: estimatedFee,
    );
  }
}
