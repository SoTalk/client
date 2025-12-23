import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/websocket/websocket_client.dart';
import '../../../../core/websocket/websocket_event.dart';
import '../../domain/usecases/accept_payment.dart';
import '../../domain/usecases/create_payment_request.dart';
import '../../domain/usecases/get_payment_history.dart';
import '../../domain/usecases/send_payment.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class _PaymentRequestReceivedEvent extends PaymentEvent {
  final String fromUserId;
  final double amountSol;
  final String? message;

  const _PaymentRequestReceivedEvent({
    required this.fromUserId,
    required this.amountSol,
    this.message,
  });

  @override
  List<Object?> get props => [fromUserId, amountSol, message];
}

class _PaymentAcceptedEvent extends PaymentEvent {
  final String transactionSig;

  const _PaymentAcceptedEvent(this.transactionSig);

  @override
  List<Object?> get props => [transactionSig];
}

class _PaymentRejectedEvent extends PaymentEvent {
  final String paymentId;

  const _PaymentRejectedEvent(this.paymentId);

  @override
  List<Object?> get props => [paymentId];
}

class _PaymentCanceledEvent extends PaymentEvent {
  final String paymentId;

  const _PaymentCanceledEvent(this.paymentId);

  @override
  List<Object?> get props => [paymentId];
}

class _PaymentConfirmedEvent extends PaymentEvent {
  final String transactionSig;

  const _PaymentConfirmedEvent(this.transactionSig);

  @override
  List<Object?> get props => [transactionSig];
}

@injectable
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final CreatePaymentRequest createPaymentRequest;
  final SendPayment sendPayment;
  final AcceptPayment acceptPayment;
  final GetPaymentHistory getPaymentHistory;
  final WebSocketClient webSocketClient;

  // WebSocket event subscription
  StreamSubscription<WebSocketEvent>? _wsEventSubscription;

  PaymentBloc({
    required this.createPaymentRequest,
    required this.sendPayment,
    required this.acceptPayment,
    required this.getPaymentHistory,
    required this.webSocketClient,
  }) : super(const PaymentInitial()) {
    on<CreatePaymentRequestEvent>(_onCreatePaymentRequest);
    on<SendPaymentEvent>(_onSendPayment);
    on<AcceptPaymentEvent>(_onAcceptPayment);
    on<LoadPaymentHistoryEvent>(_onLoadPaymentHistory);
    on<RefreshPaymentHistoryEvent>(_onRefreshPaymentHistory);

    // WebSocket event handlers
    on<_PaymentRequestReceivedEvent>(_onPaymentRequestReceived);
    on<_PaymentAcceptedEvent>(_onPaymentAccepted);
    on<_PaymentRejectedEvent>(_onPaymentRejected);
    on<_PaymentCanceledEvent>(_onPaymentCanceled);
    on<_PaymentConfirmedEvent>(_onPaymentConfirmed);

    // Listen to WebSocket events for real-time payment updates
    _listenToWebSocketEvents();
  }

  /// Listen to WebSocket events for payment updates
  void _listenToWebSocketEvents() {
    _wsEventSubscription = webSocketClient.eventStream.listen((event) {
      try {
        print('📥 PaymentBloc: Received WS event: ${event.type}');

        switch (event.type) {
          case WebSocketEventType.paymentRequest:
            _handlePaymentRequest(event.payload);
            break;

          case WebSocketEventType.paymentAccepted:
            _handlePaymentAccepted(event.payload);
            break;

          case WebSocketEventType.paymentRejected:
            _handlePaymentRejected(event.payload);
            break;

          case WebSocketEventType.paymentCanceled:
            _handlePaymentCanceled(event.payload);
            break;

          case WebSocketEventType.paymentConfirmed:
            _handlePaymentConfirmed(event.payload);
            break;

          default:
            // Ignore other events
            break;
        }
      } catch (e, stackTrace) {
        print('❌ PaymentBloc: Error handling WebSocket event: $e');
        print('Stack trace: $stackTrace');
      }
    });
  }

  /// Handle payment request received
  void _handlePaymentRequest(Map<String, dynamic> payload) {
    try {
      final paymentPayload = PaymentPayload.fromJson(payload);
      print('💰 PaymentBloc: Payment request received from ${paymentPayload.fromUserId}');
      print('   Amount: ${paymentPayload.amountSol} SOL');
      print('   Message: ${paymentPayload.message ?? "No message"}');

      add(_PaymentRequestReceivedEvent(
        fromUserId: paymentPayload.fromUserId,
        amountSol: paymentPayload.amountSol,
        message: paymentPayload.message,
      ));
    } catch (e) {
      print('❌ Error handling payment request: $e');
    }
  }

  /// Handle payment accepted
  void _handlePaymentAccepted(Map<String, dynamic> payload) {
    try {
      final paymentPayload = PaymentPayload.fromJson(payload);
      print('✅ PaymentBloc: Payment accepted');
      print('   Transaction: ${paymentPayload.transactionSig}');

      if (paymentPayload.transactionSig != null) {
        add(_PaymentAcceptedEvent(paymentPayload.transactionSig!));
      }
    } catch (e) {
      print('❌ Error handling payment accepted: $e');
    }
  }

  /// Handle payment rejected
  void _handlePaymentRejected(Map<String, dynamic> payload) {
    try {
      final paymentPayload = PaymentPayload.fromJson(payload);
      print('❌ PaymentBloc: Payment rejected');

      add(_PaymentRejectedEvent(paymentPayload.id));
    } catch (e) {
      print('❌ Error handling payment rejected: $e');
    }
  }

  /// Handle payment canceled
  void _handlePaymentCanceled(Map<String, dynamic> payload) {
    try {
      final paymentPayload = PaymentPayload.fromJson(payload);
      print('🚫 PaymentBloc: Payment canceled');

      add(_PaymentCanceledEvent(paymentPayload.id));
    } catch (e) {
      print('❌ Error handling payment canceled: $e');
    }
  }

  /// Handle payment confirmed
  void _handlePaymentConfirmed(Map<String, dynamic> payload) {
    try {
      final paymentPayload = PaymentPayload.fromJson(payload);
      print('🎉 PaymentBloc: Payment confirmed on blockchain');
      print('   Transaction: ${paymentPayload.transactionSig}');

      if (paymentPayload.transactionSig != null) {
        add(_PaymentConfirmedEvent(paymentPayload.transactionSig!));
      }
    } catch (e) {
      print('❌ Error handling payment confirmed: $e');
    }
  }

  Future<void> _onCreatePaymentRequest(
    CreatePaymentRequestEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoading(message: 'Creating payment request...'));

    final result = await createPaymentRequest(
      conversationId: event.conversationId,
      toUserId: event.toUserId,
      amount: event.amount,
      tokenMint: event.tokenMint,
      message: event.message,
    );

    result.fold(
      (failure) => emit(PaymentError(failure.message)),
      (paymentRequest) => emit(PaymentRequestCreated(paymentRequest)),
    );
  }

  Future<void> _onSendPayment(
    SendPaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentSending(message: 'Sending payment...'));

    final result = await sendPayment(
      conversationId: event.conversationId,
      toUserId: event.toUserId,
      amount: event.amount,
      tokenMint: event.tokenMint,
      message: event.message,
    );

    result.fold(
      (failure) => emit(PaymentError(failure.message)),
      (payment) => emit(PaymentSuccess(
        payment: payment,
        message: 'Payment sent successfully',
      )),
    );
  }

  Future<void> _onAcceptPayment(
    AcceptPaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoading(message: 'Accepting payment...'));

    final result = await acceptPayment(
      paymentRequestId: event.paymentRequestId,
    );

    result.fold(
      (failure) => emit(PaymentError(failure.message)),
      (payment) => emit(PaymentSuccess(
        payment: payment,
        message: 'Payment accepted successfully',
      )),
    );
  }

  Future<void> _onLoadPaymentHistory(
    LoadPaymentHistoryEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentHistoryLoading());

    final result = await getPaymentHistory(
      conversationId: event.conversationId,
      limit: event.limit,
      beforeId: event.beforeId,
    );

    result.fold(
      (failure) => emit(PaymentHistoryError(failure.message)),
      (payments) => emit(PaymentHistoryLoaded(
        payments: payments,
        hasMore: payments.length >= event.limit,
      )),
    );
  }

  Future<void> _onRefreshPaymentHistory(
    RefreshPaymentHistoryEvent event,
    Emitter<PaymentState> emit,
  ) async {
    final currentState = state;
    if (currentState is PaymentHistoryLoaded) {
      // Keep current payments while refreshing
    } else {
      emit(const PaymentHistoryLoading());
    }

    final result = await getPaymentHistory(
      conversationId: event.conversationId,
      limit: 50,
    );

    result.fold(
      (failure) => emit(PaymentHistoryError(failure.message)),
      (payments) => emit(PaymentHistoryLoaded(
        payments: payments,
        hasMore: payments.length >= 50,
      )),
    );
  }

  Future<void> _onPaymentRequestReceived(
    _PaymentRequestReceivedEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentRequestReceived(
      fromUserId: event.fromUserId,
      amountSol: event.amountSol,
      message: event.message,
    ));
  }

  Future<void> _onPaymentAccepted(
    _PaymentAcceptedEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentAccepted(event.transactionSig));
  }

  Future<void> _onPaymentRejected(
    _PaymentRejectedEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentRejected(event.paymentId));
  }

  Future<void> _onPaymentCanceled(
    _PaymentCanceledEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentCanceled(event.paymentId));
  }

  Future<void> _onPaymentConfirmed(
    _PaymentConfirmedEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(PaymentConfirmed(event.transactionSig));
  }

  @override
  Future<void> close() {
    _wsEventSubscription?.cancel();
    return super.close();
  }
}
