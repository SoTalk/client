import 'package:equatable/equatable.dart';

enum PaymentStatus {
  pending,
  accepted,
  rejected,
  expired,
  completed,
  failed,
}

enum PaymentType {
  send,
  request,
}

class PaymentRequest extends Equatable {
  final String id;
  final String conversationId;
  final String? messageId;
  final String fromUserId;
  final String toUserId;
  final int amount; // lamports
  final String? tokenMint; // null for SOL, token mint for SPL tokens
  final String message;
  final PaymentStatus status;
  final String? transactionSignature;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PaymentRequest({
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

  @override
  List<Object?> get props => [
        id,
        conversationId,
        messageId,
        fromUserId,
        toUserId,
        amount,
        tokenMint,
        message,
        status,
        transactionSignature,
        expiresAt,
        createdAt,
        updatedAt,
      ];

  PaymentRequest copyWith({
    String? id,
    String? conversationId,
    String? messageId,
    String? fromUserId,
    String? toUserId,
    int? amount,
    String? tokenMint,
    String? message,
    PaymentStatus? status,
    String? transactionSignature,
    DateTime? expiresAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentRequest(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      messageId: messageId ?? this.messageId,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      amount: amount ?? this.amount,
      tokenMint: tokenMint ?? this.tokenMint,
      message: message ?? this.message,
      status: status ?? this.status,
      transactionSignature: transactionSignature ?? this.transactionSignature,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Convert lamports to SOL
  double get amountInSol => amount / 1000000000;

  // Check if payment is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  // Check if payment is pending
  bool get isPending => status == PaymentStatus.pending && !isExpired;

  // Check if payment is completed
  bool get isCompleted => status == PaymentStatus.completed;
}
