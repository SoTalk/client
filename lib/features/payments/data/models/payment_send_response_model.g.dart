// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_send_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentSendResponseModel _$PaymentSendResponseModelFromJson(
  Map<String, dynamic> json,
) => PaymentSendResponseModel(
  transactionId: json['transaction_id'] as String,
  unsignedTx: json['unsigned_tx'] as String,
  transactionSig: json['transaction_sig'] as String?,
  fromAddress: json['from_address'] as String,
  toAddress: json['to_address'] as String,
  amount: (json['amount'] as num).toInt(),
  tokenMint: json['token_mint'] as String?,
  status: json['status'] as String,
  message: json['message'] as String,
  estimatedFee: (json['estimated_fee'] as num).toInt(),
);

Map<String, dynamic> _$PaymentSendResponseModelToJson(
  PaymentSendResponseModel instance,
) => <String, dynamic>{
  'transaction_id': instance.transactionId,
  'unsigned_tx': instance.unsignedTx,
  'transaction_sig': instance.transactionSig,
  'from_address': instance.fromAddress,
  'to_address': instance.toAddress,
  'amount': instance.amount,
  'token_mint': instance.tokenMint,
  'status': instance.status,
  'message': instance.message,
  'estimated_fee': instance.estimatedFee,
};
