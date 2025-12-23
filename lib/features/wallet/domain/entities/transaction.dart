import 'package:equatable/equatable.dart';

/// Transaction domain entity
class Transaction extends Equatable {
  final String id;
  final String userId;
  final String signature;
  final String fromAddress;
  final String toAddress;
  final int amount; // lamports or token amount
  final String? tokenMint;
  final TransactionType type;
  final TransactionStatus status;
  final Map<String, dynamic>? metadata;
  final DateTime? blockTime;
  final DateTime createdAt;

  const Transaction({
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

  @override
  List<Object?> get props => [
        id,
        userId,
        signature,
        fromAddress,
        toAddress,
        amount,
        tokenMint,
        type,
        status,
        metadata,
        blockTime,
        createdAt,
      ];

  Transaction copyWith({
    String? id,
    String? userId,
    String? signature,
    String? fromAddress,
    String? toAddress,
    int? amount,
    String? tokenMint,
    TransactionType? type,
    TransactionStatus? status,
    Map<String, dynamic>? metadata,
    DateTime? blockTime,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      signature: signature ?? this.signature,
      fromAddress: fromAddress ?? this.fromAddress,
      toAddress: toAddress ?? this.toAddress,
      amount: amount ?? this.amount,
      tokenMint: tokenMint ?? this.tokenMint,
      type: type ?? this.type,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
      blockTime: blockTime ?? this.blockTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get amount in SOL (from lamports)
  double get amountInSol => amount / 1000000000;

  /// Check if this is a sent transaction
  bool isSent(String userWalletAddress) =>
      fromAddress.toLowerCase() == userWalletAddress.toLowerCase();

  /// Check if this is a received transaction
  bool isReceived(String userWalletAddress) =>
      toAddress.toLowerCase() == userWalletAddress.toLowerCase();
}

/// Transaction type enum
enum TransactionType {
  send,
  receive,
  swap,
  stake,
  unstake,
  other;

  String get value {
    switch (this) {
      case TransactionType.send:
        return 'send';
      case TransactionType.receive:
        return 'receive';
      case TransactionType.swap:
        return 'swap';
      case TransactionType.stake:
        return 'stake';
      case TransactionType.unstake:
        return 'unstake';
      case TransactionType.other:
        return 'other';
    }
  }

  static TransactionType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'send':
        return TransactionType.send;
      case 'receive':
        return TransactionType.receive;
      case 'swap':
        return TransactionType.swap;
      case 'stake':
        return TransactionType.stake;
      case 'unstake':
        return TransactionType.unstake;
      default:
        return TransactionType.other;
    }
  }
}

/// Transaction status enum
enum TransactionStatus {
  pending,
  confirmed,
  failed;

  String get value {
    switch (this) {
      case TransactionStatus.pending:
        return 'pending';
      case TransactionStatus.confirmed:
        return 'confirmed';
      case TransactionStatus.failed:
        return 'failed';
    }
  }

  static TransactionStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return TransactionStatus.pending;
      case 'confirmed':
        return TransactionStatus.confirmed;
      case 'failed':
        return TransactionStatus.failed;
      default:
        return TransactionStatus.pending;
    }
  }
}
