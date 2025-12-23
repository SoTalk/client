import 'package:equatable/equatable.dart';

/// Payment send response domain entity
class PaymentSendResponse extends Equatable {
  final String transactionId;
  final String unsignedTx;
  final String? transactionSig;
  final String fromAddress;
  final String toAddress;
  final int amount;
  final String? tokenMint;
  final String status;
  final String message;
  final int estimatedFee;

  const PaymentSendResponse({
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

  @override
  List<Object?> get props => [
        transactionId,
        unsignedTx,
        transactionSig,
        fromAddress,
        toAddress,
        amount,
        tokenMint,
        status,
        message,
        estimatedFee,
      ];
}
