import 'package:equatable/equatable.dart';
import '../../domain/entities/payment_request.dart';

abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {
  const PaymentInitial();
}

class PaymentLoading extends PaymentState {
  final String message;

  const PaymentLoading({this.message = 'Processing...'});

  @override
  List<Object?> get props => [message];
}

class PaymentSuccess extends PaymentState {
  final PaymentRequest payment;
  final String message;

  const PaymentSuccess({
    required this.payment,
    this.message = 'Payment completed successfully',
  });

  @override
  List<Object?> get props => [payment, message];
}

class PaymentError extends PaymentState {
  final String message;

  const PaymentError(this.message);

  @override
  List<Object?> get props => [message];
}

class PaymentHistoryLoading extends PaymentState {
  const PaymentHistoryLoading();
}

class PaymentHistoryLoaded extends PaymentState {
  final List<PaymentRequest> payments;
  final bool hasMore;

  const PaymentHistoryLoaded({
    required this.payments,
    this.hasMore = false,
  });

  @override
  List<Object?> get props => [payments, hasMore];
}

class PaymentHistoryError extends PaymentState {
  final String message;

  const PaymentHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class PaymentRequestCreated extends PaymentState {
  final PaymentRequest paymentRequest;

  const PaymentRequestCreated(this.paymentRequest);

  @override
  List<Object?> get props => [paymentRequest];
}

class PaymentSending extends PaymentState {
  final String message;

  const PaymentSending({this.message = 'Sending payment...'});

  @override
  List<Object?> get props => [message];
}

// WebSocket event states
class PaymentRequestReceived extends PaymentState {
  final String fromUserId;
  final double amountSol;
  final String? message;

  const PaymentRequestReceived({
    required this.fromUserId,
    required this.amountSol,
    this.message,
  });

  @override
  List<Object?> get props => [fromUserId, amountSol, message];
}

class PaymentAccepted extends PaymentState {
  final String transactionSig;

  const PaymentAccepted(this.transactionSig);

  @override
  List<Object?> get props => [transactionSig];
}

class PaymentRejected extends PaymentState {
  final String paymentId;

  const PaymentRejected(this.paymentId);

  @override
  List<Object?> get props => [paymentId];
}

class PaymentCanceled extends PaymentState {
  final String paymentId;

  const PaymentCanceled(this.paymentId);

  @override
  List<Object?> get props => [paymentId];
}

class PaymentConfirmed extends PaymentState {
  final String transactionSig;

  const PaymentConfirmed(this.transactionSig);

  @override
  List<Object?> get props => [transactionSig];
}
