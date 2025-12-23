import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_dialog/compact_dialog.dart';
import 'package:compact_toast/compact_toast.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/security/passkey_auth_service.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Connect Wallet page - now with wallet generation
class ConnectWalletPage extends StatelessWidget {
  const ConnectWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: const _ConnectWalletView(),
    );
  }
}

class _ConnectWalletView extends StatefulWidget {
  const _ConnectWalletView();

  @override
  State<_ConnectWalletView> createState() => _ConnectWalletViewState();
}

class _ConnectWalletViewState extends State<_ConnectWalletView> {
  final _usernameController = TextEditingController();

  int _currentIndex = 0; // 0: main, 1: create form, 2: mnemonic display
  String _generatedMnemonic = '';

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _navigateToIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _handleBack() {
    if (_currentIndex == 0) {
      context.pop();
    } else {
      setState(() {
        _currentIndex = 0;
        _generatedMnemonic = '';
      });
    }
  }

  void _showToast(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    if (isError) {
      CompactToast.error(context, message: message);
    } else {
      CompactToast.success(context, message: message);
    }
  }

  Widget _buildLoadingProgress(BuildContext context, String? message) {
    return Container(
      child: Center(
        child: Padding(
          padding: AppSpacing.paddingH24,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated gradient circle
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.solanaGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.solanaPurple.withOpacity(0.3),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                    strokeWidth: 3,
                  ),
                ),
              ),

              AppSpacing.gapV32,

              // Progress message
              Text(
                message ?? 'Processing...',
                style: AppTypography.h4.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              AppSpacing.gapV12,

              // Progress steps
              _buildProgressSteps(message),

              AppSpacing.gapV24,

              // Info text
              Text(
                'This may take a few seconds',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSteps(String? message) {
    final steps = [
      'Generating secure keys',
      'Creating wallet',
      'Registering account',
      'Finalizing setup',
    ];

    int currentStep = 0;
    if (message != null) {
      if (message.contains('Generating'))
        currentStep = 0;
      else if (message.contains('Creating'))
        currentStep = 1;
      else if (message.contains('Registering'))
        currentStep = 2;
      else if (message.contains('Finalizing'))
        currentStep = 3;
    }

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isActive = index == currentStep;
        final isCompleted = index < currentStep;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              // Step indicator
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? AppColors.solanaGreen
                      : isActive
                      ? AppColors.solanaPurple
                      : AppColors.darkSurfaceLight,
                  border: Border.all(
                    color: isActive
                        ? AppColors.solanaPurple
                        : AppColors.darkBorder,
                    width: 2,
                  ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, size: 12, color: AppColors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              // Step text
              Expanded(
                child: Text(
                  step,
                  style: TextStyle(
                    fontSize: 14,
                    color: isActive
                        ? AppColors.white
                        : isCompleted
                        ? AppColors.solanaGreen
                        : AppColors.textSecondaryDark,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: _getAppBarTitle(),
      leading: IconButton(
        icon: const AppSvgIcon(iconName: AppIcons.arrowBack),
        onPressed: _handleBack,
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is WalletGenerated) {
            setState(() {
              _generatedMnemonic = state.mnemonic;
              _currentIndex = 2; // Navigate to mnemonic display
            });
          } else if (state is Authenticated) {
            context.go('/home');
          } else if (state is AuthError) {
            _showToast(context, state.message, isError: true);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return _buildLoadingProgress(context, state.message);
          }

          return IndexedStack(
            index: _currentIndex,
            children: [
              _buildMainView(context),
              _buildCreateWalletForm(context),
              _buildMnemonicDisplay(context),
            ],
          );
        },
      ),
    );
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Connect Wallet';
      case 1:
        return 'Create New Wallet';
      case 2:
        return 'Save Recovery Phrase';
      default:
        return 'Connect Wallet';
    }
  }

  Widget _buildMainView(BuildContext context) {
    return Container(
      child: SafeArea(
        child: Padding(
          padding: AppSpacing.paddingH24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // Wallet icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppColors.solanaGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.solanaPurple.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: AppSvgIcon(
                  iconName: AppIcons.wallet,
                  size: AppSpacing.iconSizeLG,
                  color: AppColors.white,
                ),
              ),

              AppSpacing.gapV20,

              // Title
              Text(
                'Connect Wallet',
                style: AppTypography.h3.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              AppSpacing.gapV8,

              // Subtitle
              Text(
                'Connect your Solana wallet to get started',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(),

              // Create New Wallet Button
              SizedBox(
                width: double.infinity,
                child: AppButton.primary(
                  icon: AppIcons.addCircleOutline,
                  text: 'Create New Wallet',
                  onPressed: () => _navigateToIndex(1),
                ),
              ),

              const Spacer(),

              // Info alert
              Container(
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                  border: Border.all(
                    color: AppColors.info.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    AppSvgIcon(
                      iconName: AppIcons.security,
                      color: AppColors.info,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Secure & Private',
                            style: TextStyle(
                              color: AppColors.info,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your private keys never leave your wallet',
                            style: TextStyle(
                              color: AppColors.info,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateWalletForm(BuildContext context) {
    return Container(
      child: SafeArea(
        child: Padding(
          padding: AppSpacing.paddingH24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSpacing.gapV24,

              Text(
                'Create New Wallet',
                style: AppTypography.h3.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),

              AppSpacing.gapV8,

              Text(
                'Choose a display name for your account',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondaryDark,
                ),
              ),

              AppSpacing.gapV32,

              // Username Input
              AdaptiveTextField(
                controller: _usernameController,
                placeholder: 'Enter your username',
                prefix: const AppSvgIcon(iconName: AppIcons.person, size: 20),
                style: const TextStyle(color: AppColors.textPrimaryDark),
              ),

              const Spacer(),

              // Create Button
              SizedBox(
                width: double.infinity,
                child: AppButton(
                  text: 'Generate Wallet',
                  onPressed: () {
                    if (_usernameController.text.trim().isEmpty) {
                      _showToast(
                        context,
                        'Please enter a username',
                        isError: true,
                      );
                      return;
                    }

                    context.read<AuthBloc>().add(
                      GenerateWalletEvent(
                        username: _usernameController.text.trim(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMnemonicDisplay(BuildContext context) {
    final words = _generatedMnemonic.split(' ');

    return Container(
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: AppSpacing.paddingH24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: AppSpacing.spacing32),

                // Title
                Text(
                  'Your Recovery Phrase',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: AppSpacing.spacing8),

                // Description
                Text(
                  'Write down these words in order. This is the only way to recover your wallet.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondaryDark,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: AppSpacing.spacing24),

                // Compact warning
                Container(
                  padding: EdgeInsets.all(AppSpacing.spacing12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                    border: Border.all(
                      color: AppColors.warning.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      AppSvgIcon(
                        iconName: AppIcons.shield,
                        color: AppColors.warning,
                        size: 18,
                      ),
                      SizedBox(width: AppSpacing.spacing8),
                      Expanded(
                        child: Text(
                          'Never share this phrase. Store it offline safely.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.warning,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppSpacing.spacing24),

                // Mnemonic words - clean grid
                Container(
                  padding: EdgeInsets.all(AppSpacing.spacing16),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurfaceLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                    border: Border.all(color: AppColors.darkBorder, width: 1),
                  ),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.5,
                        ),
                    itemCount: words.length,
                    itemBuilder: (context, index) {
                      return _buildSimpleMnemonicWord(index + 1, words[index]);
                    },
                  ),
                ),

                SizedBox(height: AppSpacing.spacing24),

                // Action buttons in a grid
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  childAspectRatio: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildActionButton(
                      context,
                      icon: AppIcons.copy,
                      label: 'Copy',
                      onPressed: () => _copyMnemonic(context),
                    ),
                    _buildActionButton(
                      context,
                      icon: AppIcons.download,
                      label: 'Save File',
                      onPressed: () => _showSaveDialog(context),
                    ),
                  ],
                ),

                SizedBox(height: AppSpacing.spacing24),

                // Warning before continue
                Container(
                  padding: EdgeInsets.all(AppSpacing.spacing12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.error,
                        size: 20,
                      ),
                      SizedBox(width: AppSpacing.spacing8),
                      Expanded(
                        child: Text(
                          'Make sure you\'ve saved your recovery phrase before continuing!',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: AppSpacing.spacing16),

                // Continue button
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    text: 'I\'ve Saved It Securely',
                    onPressed: () => _showConfirmDialog(context),
                  ),
                ),

                SizedBox(height: AppSpacing.spacing32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return AppButton.outline(
      size: AppButtonSize.small,
      icon: icon,
      text: label,
      onPressed: onPressed,
    );
  }

  void _showSaveDialog(BuildContext context) {
    CompactDialog.show(
      context: context,
      title: 'Save Recovery Phrase',
      description:
          'Your recovery phrase will be saved as a text file.\n\n⚠️  Store this file in a secure location. Never share it with anyone!',
      primaryButtonText: 'Save File',
      secondaryButtonText: 'Cancel',
      onPrimaryPressed: () {
        _saveAsTextFile(context);
      },
    );
  }

  void _showConfirmDialog(BuildContext context) {
    CompactDialog.showDestructive(
      context: context,
      title: 'Final Warning',
      description:
          'Have you saved your recovery phrase?\n\nWithout it, you will NEVER be able to recover your wallet if you lose access.\n\nMake sure you:\n✓ Saved it in a secure location\n✓ Backed it up offline\n✓ Never shared it with anyone',
      primaryButtonText: 'Yes, I\'ve Saved It',
      secondaryButtonText: 'Go Back',
      onConfirm: () async {
        context.read<AuthBloc>().add(const ConfirmMnemonicSavedEvent());
        // After confirming, show biometric setup option
        await Future.delayed(const Duration(milliseconds: 300));
        if (context.mounted) {
          _showBiometricSetupDialog(context);
        }
      },
    );
  }

  Future<void> _showBiometricSetupDialog(BuildContext context) async {
    final biometricService = getIt<BiometricAuthService>();
    final passkeyService = getIt<PasskeyAuthService>();

    // Check available authentication methods
    final biometricAvailable = await biometricService.isBiometricAvailable();
    final passkeySupported = await passkeyService.isPasskeySupported();

    if (!biometricAvailable && !passkeySupported) {
      // No authentication methods available
      return;
    }

    if (!context.mounted) return;

    // Get user info
    final authState = context.read<AuthBloc>().state;
    String? userId;
    String? username;
    if (authState is Authenticated) {
      userId = authState.user.id;
      username = authState.user.username;
    }

    // Show options dialog
    CompactDialog.show(
      context: context,
      title: 'Secure Your Wallet',
      description:
          'Choose how you want to authenticate payments and access your wallet:\n\n'
          '🔐 Passkey: Most secure, works across devices\n'
          '👆 Biometric: Quick unlock with fingerprint/face',
      primaryButtonText: passkeySupported ? 'Enable Passkey' : 'Enable Biometric',
      secondaryButtonText: 'Skip for Now',
      onPrimaryPressed: () async {
        if (passkeySupported && userId != null && username != null) {
          // Register passkey
          final success = await passkeyService.registerPasskey(
            userId: userId,
            username: username,
          );

          if (context.mounted) {
            if (success) {
              CompactToast.success(
                context,
                message: 'Passkey registered successfully!',
              );
              // After passkey, offer biometric too
              if (biometricAvailable) {
                await Future.delayed(const Duration(milliseconds: 500));
                if (context.mounted) {
                  await _showBiometricOnlyDialog(context, biometricService);
                }
              }
            } else {
              CompactToast.error(
                context,
                message: 'Failed to register passkey',
              );
            }
          }
        } else if (biometricAvailable) {
          // Setup biometric only
          await _setupBiometric(context, biometricService);
        }
      },
    );
  }

  Future<void> _showBiometricOnlyDialog(
    BuildContext context,
    BiometricAuthService biometricService,
  ) async {
    final biometricName = await biometricService.getBiometricTypeName();

    if (!context.mounted) return;

    CompactDialog.show(
      context: context,
      title: 'Also Enable $biometricName?',
      description:
          'You can also use $biometricName for quick wallet access.',
      primaryButtonText: 'Enable $biometricName',
      secondaryButtonText: 'Skip',
      onPrimaryPressed: () async {
        await _setupBiometric(context, biometricService);
      },
    );
  }

  Future<void> _setupBiometric(
    BuildContext context,
    BiometricAuthService biometricService,
  ) async {
    final biometricName = await biometricService.getBiometricTypeName();

    final authenticated = await biometricService.authenticate(
      localizedReason: 'Authenticate to enable $biometricName for your wallet',
    );

    if (context.mounted) {
      if (authenticated) {
        await biometricService.enableBiometric();
        CompactToast.success(
          context,
          message: '$biometricName enabled successfully!',
        );
      } else {
        CompactToast.error(
          context,
          message: 'Authentication failed. $biometricName not enabled.',
        );
      }
    }
  }

  void _copyMnemonic(BuildContext context) {
    Clipboard.setData(ClipboardData(text: _generatedMnemonic));
    _showToast(context, 'Recovery phrase copied to clipboard');
  }

  Future<void> _saveAsTextFile(BuildContext context) async {
    try {
      // Prepare file content
      final content =
          '''
SoTalk Wallet Recovery Phrase
==============================

IMPORTANT: Keep this phrase safe and private!
This is the ONLY way to recover your wallet.

Recovery Phrase:
${_generatedMnemonic.split(' ').asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}

==============================
Generated: ${DateTime.now().toString()}

⚠️  NEVER share this phrase with anyone!
⚠️  Store it securely offline!
''';

      // Get the save path from user
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'sotalk_recovery_phrase_$timestamp.txt';

      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Recovery Phrase',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['txt'],
      );

      if (outputPath == null) {
        // User canceled the save dialog
        return;
      }

      // Ensure the file has .txt extension
      if (!outputPath.endsWith('.txt')) {
        outputPath = '$outputPath.txt';
      }

      // Write the file
      final file = File(outputPath);
      await file.writeAsString(content);

      if (context.mounted) {
        _showToast(context, 'Recovery phrase saved successfully');
      }
    } catch (e) {
      if (context.mounted) {
        _showToast(context, 'Failed to save file: $e', isError: true);
      }
    }
  }

  Widget _buildSimpleMnemonicWord(int index, String word) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.spacing8,
        vertical: AppSpacing.spacing10,
      ),
      decoration: BoxDecoration(
        color: AppColors.darkBackground,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
        border: Border.all(color: AppColors.darkBorder, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Number
          Text(
            '$index.',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryDark,
              height: 1,
            ),
          ),
          SizedBox(width: AppSpacing.spacing6),
          // Word
          Expanded(
            child: Text(
              word,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
                height: 1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
