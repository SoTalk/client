import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:sotalk/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../bloc/payment_bloc.dart';
import '../bloc/payment_event.dart';
import '../bloc/payment_state.dart';
import '../widgets/payment_amount_input.dart';

class SendPaymentPage extends StatefulWidget {
  final String conversationId;
  final String recipientId;
  final String recipientName;

  const SendPaymentPage({
    super.key,
    required this.conversationId,
    required this.recipientId,
    required this.recipientName,
  });

  @override
  State<SendPaymentPage> createState() => _SendPaymentPageState();
}

class _SendPaymentPageState extends State<SendPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isRequest = false;

  @override
  void dispose() {
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final amount = (double.parse(_amountController.text) * 1000000000).toInt();

    if (_isRequest) {
      context.read<PaymentBloc>().add(
        CreatePaymentRequestEvent(
          conversationId: widget.conversationId,
          toUserId: widget.recipientId,
          amount: amount,
          message: _messageController.text,
        ),
      );
    } else {
      context.read<PaymentBloc>().add(
        SendPaymentEvent(
          conversationId: widget.conversationId,
          toUserId: widget.recipientId,
          amount: amount,
          message: _messageController.text.isEmpty
              ? null
              : _messageController.text,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PaymentBloc>(),
      child: BlocListener<PaymentBloc, PaymentState>(
        listener: (context, state) {
          if (state is PaymentSuccess) {
            CompactToast.success(context, message: state.message);
            context.pop();
          } else if (state is PaymentRequestCreated) {
            CompactToast.success(context, message: 'Payment request sent');
            context.pop();
          } else if (state is PaymentError) {
            CompactToast.error(context, message: state.message);
          }
        },
        child: AdaptiveScaffold(
          title: _isRequest ? 'Request Payment' : 'Send Payment',
          leading: IconButton(
            icon: const AppSvgIcon(iconName:AppIcons.close),
            onPressed: () => context.pop(),
          ),
          body: BlocBuilder<PaymentBloc, PaymentState>(
            builder: (context, state) {
              final isLoading =
                  state is PaymentLoading || state is PaymentSending;

              return Form(
                key: _formKey,
                child: ListView(
                  padding: AppSpacing.paddingH24,
                  children: [
                    // Recipient Info
                    Container(
                      padding: EdgeInsets.all(AppSpacing.spacing16),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.darkBackground,
                          ),
                          AppSpacing.gapH12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isRequest ? 'Request from' : 'Send to',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondaryDark,
                                  ),
                                ),
                                Text(
                                  widget.recipientName,
                                  style: AppTypography.bodyLarge.copyWith(
                                    color: AppColors.textPrimaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    AppSpacing.gapV24,

                    // Payment Type Toggle
                    Container(
                      padding: EdgeInsets.all(AppSpacing.spacing16),
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildTypeButton(
                              icon: AppIcons.arrowUp,
                              label: 'Send',
                              isSelected: !_isRequest,
                              onTap: () => setState(() => _isRequest = false),
                            ),
                          ),
                          AppSpacing.gapH12,
                          Expanded(
                            child: _buildTypeButton(
                              icon: AppIcons.arrowDown,
                              label: 'Request',
                              isSelected: _isRequest,
                              onTap: () => setState(() => _isRequest = true),
                            ),
                          ),
                        ],
                      ),
                    ),

                    AppSpacing.gapV24,

                    // Amount Input
                    PaymentAmountInput(
                      controller: _amountController,
                      enabled: !isLoading,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter amount';
                        }
                        final amount = double.tryParse(value);
                        if (amount == null || amount <= 0) {
                          return 'Please enter valid amount';
                        }
                        return null;
                      },
                    ),

                    AppSpacing.gapV24,

                    // Message Input
                    AdaptiveTextField(
                      controller: _messageController,
                      placeholder: 'Add a note...',
                      label: 'Message (optional)',
                      maxLines: 3,
                      enabled: !isLoading,
                      style: const TextStyle(
                        color: AppColors.textPrimaryDark,
                      ),
                    ),

                    AppSpacing.gapV32,

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        onPressed: isLoading
                            ? null
                            : () => _handleSubmit(context),
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                _isRequest ? 'Request Payment' : 'Send Payment',
                              ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton({
    required String icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return AppGestures(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.paddingV12,
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.solanaGradient : null,
          color: isSelected ? null : AppColors.darkBackground,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        ),
        child: Column(
          children: [
            AppSvgIcon(
              iconName: icon,
              size: AppSpacing.iconSizeMD,
              color: isSelected ? AppColors.white : AppColors.textSecondaryDark,
            ),
            AppSpacing.gapV4,
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                color: isSelected
                    ? AppColors.white
                    : AppColors.textSecondaryDark,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
