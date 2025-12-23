import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sotalk/core/theme/app_theme.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:sotalk/core/widgets/app_card.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';

/// Transaction detail page - Shows detailed transaction information
class TransactionDetailPage extends StatelessWidget {
  final String transactionId;
  final String signature;

  const TransactionDetailPage({
    super.key,
    required this.transactionId,
    required this.signature,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      title: 'Transaction Details',
      actions: [
        AppIconButton(
          icon: AppSvgIcon(
            iconName: AppIcons.compass,
            size: 20,
            color: theme.colorScheme.onSurface,
          ),
          onPressed: () => _openInExplorer(context),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Transaction Status Card
          _StatusCard(signature: signature),
          const SizedBox(height: 16),

          // Transaction Details
          _DetailCard(
            title: 'Transaction Details',
            children: [
              _DetailRow(label: 'Signature', value: signature, copyable: true),
              const Divider(height: 24),
              _DetailRow(
                label: 'Transaction ID',
                value: transactionId,
                copyable: true,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Actions
          AppButton(
            icon: AppIcons.compass,
            text: 'View on Solana Explorer',
            onPressed: () => _openInExplorer(context),
          ),
        ],
      ),
    );
  }

  void _openInExplorer(BuildContext context) async {
    final url = 'https://explorer.solana.com/tx/$signature?cluster=devnet';
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        CompactToast.error(
          context,
          message: 'Could not open browser',
          duration: const Duration(seconds: 2),
        );
      }
    }
  }
}

// Status Card Widget
class _StatusCard extends StatelessWidget {
  final String signature;

  const _StatusCard({required this.signature});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.solanaGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const AppSvgIcon(
              iconName: AppIcons.checkCircle,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Transaction Confirmed',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'SUCCESS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Detail Card Widget
class _DetailCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

// Detail Row Widget
class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool copyable;

  const _DetailRow({
    required this.label,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                _formatValue(value),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
            ),
            if (copyable) ...[
              const SizedBox(width: 8),
              AppIconButton(
                icon: const AppSvgIcon(iconName: AppIcons.copy, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: value));
                  CompactToast.success(
                    context,
                    message: 'Copied to clipboard',
                    duration: const Duration(seconds: 1),
                  );
                },
                padding: const EdgeInsets.all(4),
              ),
            ],
          ],
        ),
      ],
    );
  }

  String _formatValue(String value) {
    if (value.length > 32) {
      return '${value.substring(0, 16)}...${value.substring(value.length - 16)}';
    }
    return value;
  }
}
