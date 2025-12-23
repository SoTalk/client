import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/transaction.dart';

part 'transaction_model.g.dart';

/// Transaction data model for API responses
/// Maps JSON from backend to domain Transaction entity
@JsonSerializable()
class TransactionModel {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  final String signature;
  @JsonKey(name: 'from_address')
  final String fromAddress;
  @JsonKey(name: 'to_address')
  final String toAddress;
  final int amount;
  @JsonKey(name: 'token_mint')
  final String? tokenMint;
  final String type;
  final String status;
  final Map<String, dynamic>? metadata;
  @JsonKey(name: 'block_time')
  final DateTime? blockTime;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.signature,
    required this.fromAddress,
    required this.toAddress,
    required this.amount,
    this.tokenMint,
    required this.type,
    required this.status,
    this.metadata,
    this.blockTime,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);

  Map<String, dynamic> toJson() => _$TransactionModelToJson(this);

  /// Convert model to domain entity
  Transaction toEntity() {
    return Transaction(
      id: id,
      userId: userId,
      signature: signature,
      fromAddress: fromAddress,
      toAddress: toAddress,
      amount: amount,
      tokenMint: tokenMint,
      type: TransactionType.fromString(type),
      status: TransactionStatus.fromString(status),
      metadata: metadata,
      blockTime: blockTime,
      createdAt: createdAt,
    );
  }

  /// Create model from domain entity
  factory TransactionModel.fromEntity(Transaction transaction) {
    return TransactionModel(
      id: transaction.id,
      userId: transaction.userId,
      signature: transaction.signature,
      fromAddress: transaction.fromAddress,
      toAddress: transaction.toAddress,
      amount: transaction.amount,
      tokenMint: transaction.tokenMint,
      type: transaction.type.value,
      status: transaction.status.value,
      metadata: transaction.metadata,
      blockTime: transaction.blockTime,
      createdAt: transaction.createdAt,
    );
  }
}
