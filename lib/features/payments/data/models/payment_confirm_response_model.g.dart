// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_confirm_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentConfirmResponseModel _$PaymentConfirmResponseModelFromJson(
  Map<String, dynamic> json,
) => PaymentConfirmResponseModel(
  transactionId: json['transaction_id'] as String,
  transactionSig: json['transaction_sig'] as String,
  status: json['status'] as String,
  message: json['message'] as String,
);

Map<String, dynamic> _$PaymentConfirmResponseModelToJson(
  PaymentConfirmResponseModel instance,
) => <String, dynamic>{
  'transaction_id': instance.transactionId,
  'transaction_sig': instance.transactionSig,
  'status': instance.status,
  'message': instance.message,
};
