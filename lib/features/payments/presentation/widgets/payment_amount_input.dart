import 'package:flutter/material.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/constants/app_icons.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class PaymentAmountInput extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final String hint;
  final bool enabled;

  const PaymentAmountInput({
    super.key,
    required this.controller,
    this.validator,
    this.label = 'Amount (SOL)',
    this.hint = '0.0',
    this.enabled = true,
  });

  @override
  State<PaymentAmountInput> createState() => _PaymentAmountInputState();
}

class _PaymentAmountInputState extends State<PaymentAmountInput> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimaryDark,
            fontWeight: FontWeight.w500,
          ),
        ),
        AppSpacing.gapV8,
        Container(
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Row(
            children: [
              // SOL Icon
              Padding(
                padding: AppSpacing.paddingH16,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.solanaGradient,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                  ),
                  child: AppSvgIcon(iconName:
                    AppIcons.currencyBitcoin,
                    size: AppSpacing.iconSizeSM,
                    color: AppColors.white,
                  ),
                ),
              ),
              // Amount Input
              Expanded(
                child: TextFormField(
                  controller: widget.controller,
                  enabled: widget.enabled,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,9}'),
                    ),
                  ],
                  style: AppTypography.h3.copyWith(
                    color: AppColors.textPrimaryDark,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hintStyle: AppTypography.h3.copyWith(
                      color: AppColors.textSecondaryDark,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  validator: widget.validator,
                ),
              ),
              // SOL Label
              Padding(
                padding: AppSpacing.paddingH16,
                child: Text(
                  'SOL',
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.textSecondaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
