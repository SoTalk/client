import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:sotalk/core/widgets/app_button.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

/// Welcome page - first screen users see
/// Introduces the app and provides connect wallet button
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Redirect to home if user is authenticated
        if (state is Authenticated) {
          context.go('/home');
        }
      },
      child: AdaptiveScaffold(
        title: null,
        body: Container(
          child: SafeArea(
            child: Padding(
              padding: AppSpacing.paddingH24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Logo with gradient
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: AppColors.solanaGradient,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.solanaPurple.withOpacity(0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const AppSvgIcon(
                      iconName: AppIcons.chatBubble,
                      size: 40,
                      color: AppColors.white,
                    ),
                  ),

                  SizedBox(height: AppSpacing.spacing24),

                  // App Name
                  Text(
                    'SoTalk',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                      height: 1.2,
                    ),
                  ),

                  SizedBox(height: AppSpacing.spacing8),

                  // Tagline
                  Text(
                    'Secure Web3 messaging on Solana',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondaryDark,
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: AppSpacing.spacing24),

                  // Feature badges
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.spacing8,
                    runSpacing: AppSpacing.spacing8,
                    children: [
                      _buildBadge(AppIcons.lock, 'Encrypted'),
                      _buildBadge(AppIcons.wallet, 'Web3'),
                      _buildBadge(AppIcons.bolt, 'Fast'),
                    ],
                  ),

                  const Spacer(),

                  // Features card
                  Container(
                    padding: EdgeInsets.all(AppSpacing.spacing20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                      border: Border.all(color: AppColors.darkBorder, width: 1),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Why SoTalk?',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryDark,
                          ),
                        ),
                        SizedBox(height: AppSpacing.spacing16),
                        _buildFeature(
                          AppIcons.shield,
                          'End-to-end encrypted',
                          'Your messages are secure and private',
                        ),
                        SizedBox(height: AppSpacing.spacing16),
                        Divider(color: AppColors.darkBorder, height: 1),
                        SizedBox(height: AppSpacing.spacing16),
                        _buildFeature(
                          AppIcons.wallet,
                          'No phone number',
                          'Just your Solana wallet address',
                        ),
                        SizedBox(height: AppSpacing.spacing16),
                        Divider(color: AppColors.darkBorder, height: 1),
                        SizedBox(height: AppSpacing.spacing16),
                        _buildFeature(
                          AppIcons.payments,
                          'Built-in payments',
                          'Send SOL directly in chat',
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Main CTA button
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: 'Get Started',
                      size: AppButtonSize.medium,
                      onPressed: () {
                        context.push('/connect-wallet');
                      },
                    ),
                  ),

                  SizedBox(height: AppSpacing.spacing12),

                  // Secondary button
                  SizedBox(
                    width: double.infinity,
                    child: AppButton.ghost(
                      text: 'Learn More',
                      size: AppButtonSize.medium,
                      onPressed: () {
                        _showAboutBottomSheet(context);
                      },
                    ),
                  ),

                  SizedBox(height: AppSpacing.spacing24),

                  // Trust badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppSvgIcon(
                        iconName: AppIcons.verified,
                        size: 16,
                        color: AppColors.success,
                      ),
                      SizedBox(width: AppSpacing.spacing6),
                      Text(
                        'Trusted by 10K+ users',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondaryDark,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.spacing24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(String icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(AppSpacing.spacing8),
          decoration: BoxDecoration(
            color: AppColors.solanaPurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
          ),
          child: AppSvgIcon(
            iconName: icon,
            size: 20,
            color: AppColors.solanaPurple,
          ),
        ),
        SizedBox(width: AppSpacing.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryDark,
                  height: 1.5,
                ),
              ),
              SizedBox(height: AppSpacing.spacing2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondaryDark,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAboutBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXL),
        ),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.all(AppSpacing.spacing24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'About SoTalk',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryDark,
                  ),
                ),
                AppIconButton(
                  icon: AppSvgIcon(
                    iconName: AppIcons.close,
                    color: AppColors.textSecondaryDark,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.spacing16),

            // Description
            Text(
              'A secure, decentralized messaging platform built on Solana blockchain.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryDark,
                height: 1.5,
              ),
            ),
            SizedBox(height: AppSpacing.spacing24),

            // Features card
            Container(
              padding: EdgeInsets.all(AppSpacing.spacing16),
              decoration: BoxDecoration(
                color: AppColors.darkBackground,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                border: Border.all(color: AppColors.darkBorder, width: 1),
              ),
              child: Column(
                children: [
                  _buildInfoRow(AppIcons.shield, 'End-to-end encryption'),
                  SizedBox(height: AppSpacing.spacing12),
                  Divider(color: AppColors.darkBorder, height: 1),
                  SizedBox(height: AppSpacing.spacing12),
                  _buildInfoRow(AppIcons.wallet, 'Wallet-based identity'),
                  SizedBox(height: AppSpacing.spacing12),
                  Divider(color: AppColors.darkBorder, height: 1),
                  SizedBox(height: AppSpacing.spacing12),
                  _buildInfoRow(AppIcons.payments, 'Built-in payments'),
                  SizedBox(height: AppSpacing.spacing12),
                  Divider(color: AppColors.darkBorder, height: 1),
                  SizedBox(height: AppSpacing.spacing12),
                  _buildInfoRow(AppIcons.speed, 'Lightning fast'),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.spacing24),

            // CTA Button
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Get Started',
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push('/connect-wallet');
                },
              ),
            ),

            // Add bottom padding for safe area
            SizedBox(height: AppSpacing.spacing16),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String icon, String text) {
    return Row(
      children: [
        AppSvgIcon(iconName: icon, size: 20, color: AppColors.solanaPurple),
        SizedBox(width: AppSpacing.spacing12),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimaryDark,
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(String icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing12,
        vertical: AppSpacing.spacing8,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.darkBorder, width: 1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSvgIcon(iconName: icon, size: 14, color: AppColors.solanaPurple),
          SizedBox(width: AppSpacing.spacing6),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.textPrimaryDark),
          ),
        ],
      ),
    );
  }
}
