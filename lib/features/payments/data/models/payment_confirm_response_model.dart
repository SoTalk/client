import 'package:json_annotation/json_annotation.dart';

import '../../../wallet/domain/entities/payment_confirm_response.dart';

part 'payment_confirm_response_model.g.dart';

/// Payment confirm response model
@JsonSerializable()
class PaymentConfirmResponseModel {
  @JsonKey(name: 'transaction_id')
  final String transactionId;

  @JsonKey(name: 'transaction_sig')
  final String transactionSig;

  final String status;
  final String message;

  PaymentConfirmResponseModel({
    required this.transactionId,
    required this.transactionSig,
    required this.status,
    required this.message,
  });

  factory PaymentConfirmResponseModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentConfirmResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentConfirmResponseModelToJson(this);

  /// Convert model to domain entity
  PaymentConfirmResponse toEntity() {
    return PaymentConfirmResponse(
      transactionId: transactionId,
      transactionSig: transactionSig,
      status: status,
      message: message,
    );
  }
}
