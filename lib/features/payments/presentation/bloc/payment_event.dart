import 'package:equatable/equatable.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class CreatePaymentRequestEvent extends PaymentEvent {
  final String conversationId;
  final String toUserId;
  final int amount;
  final String? tokenMint;
  final String message;

  const CreatePaymentRequestEvent({
    required this.conversationId,
    required this.toUserId,
    required this.amount,
    this.tokenMint,
    required this.message,
  });

  @override
  List<Object?> get props => [conversationId, toUserId, amount, tokenMint, message];
}

class SendPaymentEvent extends PaymentEvent {
  final String conversationId;
  final String toUserId;
  final int amount;
  final String? tokenMint;
  final String? message;

  const SendPaymentEvent({
    required this.conversationId,
    required this.toUserId,
    required this.amount,
    this.tokenMint,
    this.message,
  });

  @override
  List<Object?> get props => [conversationId, toUserId, amount, tokenMint, message];
}

class AcceptPaymentEvent extends PaymentEvent {
  final String paymentRequestId;

  const AcceptPaymentEvent(this.paymentRequestId);

  @override
  List<Object?> get props => [paymentRequestId];
}

class RejectPaymentEvent extends PaymentEvent {
  final String paymentRequestId;

  const RejectPaymentEvent(this.paymentRequestId);

  @override
  List<Object?> get props => [paymentRequestId];
}

class LoadPaymentHistoryEvent extends PaymentEvent {
  final String? conversationId;
  final int limit;
  final String? beforeId;

  const LoadPaymentHistoryEvent({
    this.conversationId,
    this.limit = 50,
    this.beforeId,
  });

  @override
  List<Object?> get props => [conversationId, limit, beforeId];
}

class RefreshPaymentHistoryEvent extends PaymentEvent {
  final String? conversationId;

  const RefreshPaymentHistoryEvent({this.conversationId});

  @override
  List<Object?> get props => [conversationId];
}
