import 'package:equatable/equatable.dart';

/// Payment confirm response domain entity
class PaymentConfirmResponse extends Equatable {
  final String transactionId;
  final String transactionSig;
  final String status;
  final String message;

  const PaymentConfirmResponse({
    required this.transactionId,
    required this.transactionSig,
    required this.status,
    required this.message,
  });

  @override
  List<Object?> get props => [
        transactionId,
        transactionSig,
        status,
        message,
      ];
}
