import 'package:flutter/material.dart';
import 'package:compact_toast/compact_toast.dart';
import '../constants/app_icons.dart';
import '../widgets/app_svg_icon.dart';
import '../widgets/app_button.dart';
import '../widgets/adaptive/adaptive_text_field.dart';
import '../theme/app_spacing.dart';
import '../theme/app_colors.dart';

/// Invite Modal - Modern, professional design
/// Shows when user tries to message an unregistered wallet address
class InviteModal extends StatefulWidget {
  final String walletAddress;
  final Function(String email) onInvite;

  const InviteModal({
    super.key,
    required this.walletAddress,
    required this.onInvite,
  });

  @override
  State<InviteModal> createState() => _InviteModalState();
}

class _InviteModalState extends State<InviteModal> {
  final _emailController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleInvite() async {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      CompactToast.error(context, message: 'Please enter an email address');
      return;
    }

    // Basic email validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      CompactToast.error(
        context,
        message: 'Please enter a valid email address',
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      await widget.onInvite(email);
      if (mounted) {
        Navigator.of(context).pop();
        CompactToast.success(context, message: 'Invitation sent successfully!');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSending = false);
        CompactToast.error(context, message: 'Failed to send invitation');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: theme.colorScheme.surface,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.solanaGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const AppSvgIcon(
                    iconName: AppIcons.userPlus,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
                AppSpacing.gapH12,
                Expanded(
                  child: Text(
                    'User Not Found',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  icon: const AppSvgIcon(iconName: AppIcons.close, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            AppSpacing.gapV20,

            // Message
            Text(
              'This wallet address is not registered on SoTalk yet.',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
            ),

            AppSpacing.gapV12,

            // Wallet Address Display
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.colorScheme.outline, width: 1),
              ),
              child: Row(
                children: [
                  const AppSvgIcon(iconName: AppIcons.wallet, size: 16),
                  AppSpacing.gapH8,
                  Expanded(
                    child: Text(
                      _truncateAddress(widget.walletAddress),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            AppSpacing.gapV20,

            // Invitation Section
            Text(
              'Send Invitation',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),

            AppSpacing.gapV8,

            Text(
              'Enter their email address and we\'ll send them an invitation to join SoTalk.',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            AppSpacing.gapV16,

            // Email Input
            AdaptiveTextField(
              controller: _emailController,
              placeholder: 'Enter email address',
              keyboardType: TextInputType.emailAddress,
              prefix: const AppSvgIcon(iconName: AppIcons.atSign, size: 18),
              enabled: !_isSending,
            ),

            AppSpacing.gapV24,

            // Actions
            Row(
              children: [
                Expanded(
                  child: AppButton.outline(
                    text: 'Cancel',
                    onPressed: _isSending
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ),
                AppSpacing.gapH12,
                Expanded(
                  child: AppButton(
                    text: _isSending ? 'Sending...' : 'Send Invite',
                    onPressed: _isSending ? null : _handleInvite,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _truncateAddress(String address) {
    if (address.length <= 16) return address;
    return '${address.substring(0, 8)}...${address.substring(address.length - 8)}';
  }
}
