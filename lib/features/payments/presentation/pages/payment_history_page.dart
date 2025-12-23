import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotalk/core/constants/app_icons.dart';
import 'package:sotalk/core/widgets/app_svg_icon.dart';
import 'package:sotalk/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../bloc/payment_bloc.dart';
import '../bloc/payment_event.dart';
import '../bloc/payment_state.dart';
import '../widgets/payment_request_card.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';

class PaymentHistoryPage extends StatefulWidget {
  final String? conversationId;

  const PaymentHistoryPage({super.key, this.conversationId});

  @override
  State<PaymentHistoryPage> createState() => _PaymentHistoryPageState();
}

class _PaymentHistoryPageState extends State<PaymentHistoryPage> {
  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  void _loadPayments() {
    context.read<PaymentBloc>().add(
      LoadPaymentHistoryEvent(conversationId: widget.conversationId),
    );
  }

  void _refreshPayments() {
    context.read<PaymentBloc>().add(
      RefreshPaymentHistoryEvent(conversationId: widget.conversationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PaymentBloc>(),
      child: AdaptiveScaffold(
        title: 'Payment History',
        leading: IconButton(
          icon: AppSvgIcon(iconName: AppIcons.arrowBack),
          onPressed: () => context.pop(),
        ),
        body: BlocBuilder<PaymentBloc, PaymentState>(
          builder: (context, state) {
            if (state is PaymentHistoryLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.solanaPurple,
                  ),
                ),
              );
            }

            if (state is PaymentHistoryError) {
              return Center(
                child: AppEmptyState(
                  icon: AppIcons.errorOutline,
                  title: 'Error',
                  description: state.message,
                  actionLabel: 'Retry',
                  onAction: _loadPayments,
                ),
              );
            }

            if (state is PaymentHistoryLoaded) {
              if (state.payments.isEmpty) {
                return Center(
                  child: AppEmptyState(
                    icon: AppIcons.payments,
                    title: 'No Payments',
                    description: widget.conversationId != null
                        ? 'No payment history in this conversation'
                        : 'You haven\'t made any payments yet',
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => _refreshPayments(),
                child: ListView.separated(
                  padding: AppSpacing.paddingH16,
                  itemCount: state.payments.length,
                  separatorBuilder: (_, __) => AppSpacing.gapV12,
                  itemBuilder: (context, index) {
                    final payment = state.payments[index];
                    return PaymentRequestCard(
                      payment: payment,
                      isCurrentUser: true, // TODO: Check actual current user
                      onAccept: payment.isPending
                          ? () {
                              context.read<PaymentBloc>().add(
                                AcceptPaymentEvent(payment.id),
                              );
                            }
                          : null,
                    );
                  },
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
