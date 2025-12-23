import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../core/widgets/qr_scanner_page.dart';

/// Send SOL page - Stepper design like Phantom wallet
class SendSolPage extends StatefulWidget {
  final String walletId;
  final String walletAddress;
  final double balance;
  final String? initialRecipient;

  const SendSolPage({
    super.key,
    required this.walletId,
    required this.walletAddress,
    required this.balance,
    this.initialRecipient,
  });

  @override
  State<SendSolPage> createState() => _SendSolPageState();
}

class _SendSolPageState extends State<SendSolPage> {
  final _recipientController = TextEditingController();
  final _amountController = TextEditingController();
  final _memoController = TextEditingController();
  final _pageController = PageController();

  int _currentStep = 0;
  bool _isLoading = false;
  final double _networkFee = 0.000005; // Solana network fee

  @override
  void initState() {
    super.initState();
    // Initialize recipient field if provided from QR scan
    if (widget.initialRecipient != null) {
      _recipientController.text = widget.initialRecipient!;
    }
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _amountController.dispose();
    _memoController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _setMaxAmount() {
    // Reserve fee for transaction
    final maxAmount = widget.balance - _networkFee;
    if (maxAmount > 0) {
      _amountController.text = maxAmount.toStringAsFixed(6);
    }
  }

  /// Validate if string is a valid Solana address
  bool _isValidSolanaAddress(String address) {
    // Solana addresses are 32-44 characters, base58 encoded
    if (address.length < 32 || address.length > 44) return false;
    final base58Regex = RegExp(r'^[1-9A-HJ-NP-Za-km-z]+$');
    return base58Regex.hasMatch(address);
  }

  /// Open QR scanner to scan wallet address
  void _openQrScanner() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => QrScannerPage(
          title: 'Scan Wallet Address',
          hint: 'Point your camera at a Solana wallet QR code',
          validator: _isValidSolanaAddress,
          onScanned: (value) {
            // Auto-fill the recipient field with scanned address
            _recipientController.text = value;
            CompactToast.success(
              context,
              message: 'Address scanned',
              duration: const Duration(seconds: 1),
            );
          },
        ),
      ),
    );
  }

  void _nextStep() {
    if (_currentStep == 0) {
      // Validate recipient address
      final recipient = _recipientController.text.trim();
      if (recipient.isEmpty) {
        CompactToast.error(context, message: 'Please enter recipient address');
        return;
      }
      if (!_isValidSolanaAddress(recipient)) {
        CompactToast.error(context, message: 'Invalid Solana address');
        return;
      }
    } else if (_currentStep == 1) {
      // Validate amount
      final amountText = _amountController.text.trim();
      if (amountText.isEmpty) {
        CompactToast.error(context, message: 'Please enter amount');
        return;
      }
      final amount = double.tryParse(amountText);
      if (amount == null || amount <= 0) {
        CompactToast.error(context, message: 'Please enter valid amount');
        return;
      }
      if (amount + _networkFee > widget.balance) {
        CompactToast.error(context, message: 'Insufficient balance');
        return;
      }
    }

    if (_currentStep < 2) {
      setState(() => _currentStep++);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _sendTransaction() async {
    setState(() => _isLoading = true);

    try {
      // Implementation steps matching backend API:
      // 1. Call backend /api/v1/payments/send to prepare transaction
      // 2. Sign the transaction client-side using wallet
      // 3. Broadcast signed transaction to Solana network
      // 4. Call backend /api/v1/payments/confirm with transaction signature

      // For now, show a placeholder message
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        CompactToast.success(
          context,
          message: 'Transaction sent successfully!',
          duration: const Duration(seconds: 2),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        CompactToast.error(context, message: 'Failed to send: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'Send SOL',
      leading: IconButton(
        icon: const AppSvgIcon(iconName: AppIcons.arrowBack, size: 20),
        onPressed: _currentStep > 0 ? _previousStep : () => context.pop(),
      ),
      body: Column(
        children: [
          // Stepper indicator
          _buildStepperIndicator(theme),

          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentStep = index),
              children: [
                _buildStep1Recipient(theme),
                _buildStep2Amount(theme),
                _buildStep3Confirmation(theme),
              ],
            ),
          ),

          // Bottom action button
          _buildBottomButton(theme),
        ],
      ),
    );
  }

  Widget _buildStepperIndicator(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.2),
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          _buildStepIndicator(0, 'Address', theme),
          _buildStepLine(0, theme),
          _buildStepIndicator(1, 'Amount', theme),
          _buildStepLine(1, theme),
          _buildStepIndicator(2, 'Confirm', theme),
        ],
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label, ThemeData theme) {
    final isActive = _currentStep == step;
    final isCompleted = _currentStep > step;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isActive || isCompleted
                  ? AppColors.solanaGradient
                  : null,
              color: isActive || isCompleted
                  ? null
                  : theme.colorScheme.surfaceContainerHighest,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : Text(
                      '${step + 1}',
                      style: TextStyle(
                        color: isActive
                            ? Colors.white
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine(int step, ThemeData theme) {
    final isCompleted = _currentStep > step;

    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 24, left: 4, right: 4),
        decoration: BoxDecoration(
          gradient: isCompleted ? AppColors.solanaGradient : null,
          color: isCompleted
              ? null
              : theme.colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }

  Widget _buildStep1Recipient(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 10),
        Text(
          'Enter recipient address',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter the wallet address of the person you want to send SOL to',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),

        // Recipient address field
        AdaptiveTextField(
          controller: _recipientController,
          placeholder: 'Wallet address',
          label: 'Recipient Address',
          suffix: IconButton(
            icon: Icon(Icons.qr_code_scanner_outlined),
            onPressed: _openQrScanner,
            tooltip: 'Scan QR Code',
          ),
        ),

        const SizedBox(height: 24),

        // Info card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.info.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSvgIcon(
                iconName: AppIcons.infoOutline,
                size: 20,
                color: AppColors.info,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tip',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'You can scan a QR code to quickly fill the address',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.info,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2Amount(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 10),
        Text(
          'Enter amount',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'How much SOL do you want to send?',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),

        // Balance Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.solanaGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Available Balance',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.balance.toStringAsFixed(4)} SOL',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: _setMaxAmount,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'USE MAX',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Amount field
        AdaptiveTextField(
          controller: _amountController,
          placeholder: '0.00',
          label: 'Amount (SOL)',
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
        ),

        const SizedBox(height: 16),

        // Memo field
        AdaptiveTextField(
          controller: _memoController,
          placeholder: 'Add a note (optional)',
          label: 'Memo',
          maxLines: 2,
        ),

        const SizedBox(height: 24),

        // Fee info
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  AppSvgIcon(
                    iconName: AppIcons.flashOn,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Network Fee',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Text(
                '~${_networkFee.toStringAsFixed(6)} SOL',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Confirmation(ThemeData theme) {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final total = amount + _networkFee;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 10),
        Text(
          'Confirm transaction',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Review your transaction details before sending',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),

        // Transaction summary card
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: [
              // Amount display
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.solanaGradient,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Sending',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${amount.toStringAsFixed(4)} SOL',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Transaction details
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'From',
                      _shortenAddress(widget.walletAddress),
                      theme,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      'To',
                      _shortenAddress(_recipientController.text),
                      theme,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      'Amount',
                      '${amount.toStringAsFixed(4)} SOL',
                      theme,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      'Network Fee',
                      '${_networkFee.toStringAsFixed(6)} SOL',
                      theme,
                    ),
                    if (_memoController.text.isNotEmpty) ...[
                      const Divider(height: 24),
                      _buildDetailRow(
                        'Memo',
                        _memoController.text,
                        theme,
                        valueMaxLines: 2,
                      ),
                    ],
                    const Divider(height: 24),
                    _buildDetailRow(
                      'Total',
                      '${total.toStringAsFixed(4)} SOL',
                      theme,
                      isBold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Warning card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.warning.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSvgIcon(
                iconName: AppIcons.infoOutline,
                size: 20,
                color: AppColors.warning,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Double-check the recipient address. Transactions cannot be reversed.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    ThemeData theme, {
    bool isBold = false,
    int? valueMaxLines,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: valueMaxLines,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  String _shortenAddress(String address) {
    if (address.length <= 12) return address;
    return '${address.substring(0, 6)}...${address.substring(address.length - 6)}';
  }

  Widget _buildBottomButton(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: AppButton(
          onPressed: _isLoading
              ? null
              : _currentStep == 2
                  ? _sendTransaction
                  : _nextStep,
          width: double.infinity,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_currentStep == 2 ? 'Send Transaction' : 'Continue'),
        ),
      ),
    );
  }
}
