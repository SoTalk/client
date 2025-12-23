// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransactionModel _$TransactionModelFromJson(Map<String, dynamic> json) =>
    TransactionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      signature: json['signature'] as String,
      fromAddress: json['from_address'] as String,
      toAddress: json['to_address'] as String,
      amount: (json['amount'] as num).toInt(),
      tokenMint: json['token_mint'] as String?,
      type: json['type'] as String,
      status: json['status'] as String,
      metadata: json['metadata'] as Map<String, dynamic>?,
      blockTime: json['block_time'] == null
          ? null
          : DateTime.parse(json['block_time'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$TransactionModelToJson(TransactionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'signature': instance.signature,
      'from_address': instance.fromAddress,
      'to_address': instance.toAddress,
      'amount': instance.amount,
      'token_mint': instance.tokenMint,
      'type': instance.type,
      'status': instance.status,
      'metadata': instance.metadata,
      'block_time': instance.blockTime?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
    };
