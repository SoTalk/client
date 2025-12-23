import 'package:flutter/material.dart';
import 'package:compact_toast/compact_toast.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/security/passkey_auth_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../core/widgets/settings/settings_widgets.dart';
import '../../../../injection.dart';

class SecuritySettingsPage extends StatefulWidget {
  const SecuritySettingsPage({super.key});

  @override
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState();
}

class _SecuritySettingsPageState extends State<SecuritySettingsPage> {
  final _passkeyService = getIt<PasskeyAuthService>();
  final _biometricService = getIt<BiometricAuthService>();

  bool _isPasskeyRegistered = false;
  bool _isBiometricEnabled = false;
  bool _isPasskeySupported = false;
  bool _isBiometricAvailable = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSecurityStatus();
  }

  Future<void> _loadSecurityStatus() async {
    try {
      final passkeyRegistered = await _passkeyService.isPasskeyRegistered();
      final passkeySupported = await _passkeyService.isPasskeySupported();
      final biometricEnabled = await _biometricService.isBiometricEnabled();
      final biometricAvailable =
          await _biometricService.isBiometricAvailable();

      setState(() {
        _isPasskeyRegistered = passkeyRegistered;
        _isPasskeySupported = passkeySupported;
        _isBiometricEnabled = biometricEnabled;
        _isBiometricAvailable = biometricAvailable;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        CompactToast.error(context, message: 'Failed to load security status');
      }
    }
  }

  Future<void> _togglePasskey(bool value) async {
    if (value) {
      // Register passkey
      // TODO: Get actual user ID and username from auth state
      final success = await _passkeyService.registerPasskey(
        userId: 'user-id',
        username: 'username',
      );

      if (success) {
        setState(() => _isPasskeyRegistered = true);
        if (mounted) {
          CompactToast.success(context, message: 'Passkey registered');
        }
      } else {
        if (mounted) {
          CompactToast.error(context, message: 'Failed to register passkey');
        }
      }
    } else {
      // Unregister passkey
      await _passkeyService.unregisterPasskey();
      setState(() => _isPasskeyRegistered = false);
      if (mounted) {
        CompactToast.success(context, message: 'Passkey removed');
      }
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    try {
      if (value) {
        await _biometricService.enableBiometric();
        setState(() => _isBiometricEnabled = true);
        if (mounted) {
          CompactToast.success(context, message: 'Biometric enabled');
        }
      } else {
        await _biometricService.disableBiometric();
        setState(() => _isBiometricEnabled = false);
        if (mounted) {
          CompactToast.success(context, message: 'Biometric disabled');
        }
      }
    } catch (e) {
      if (mounted) {
        CompactToast.error(context, message: 'Failed to update biometric');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return AdaptiveScaffold(
        title: 'Security',
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return AdaptiveScaffold(
      title: 'Security',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),

          // Passkeys Section
          const SettingsSectionHeader(title: 'Passkeys'),
          SettingsCard(
            children: [
              SettingsSwitchTile(
                icon: AppIcons.lock,
                title: 'Enable Passkeys',
                subtitle: _isPasskeySupported
                    ? (_isPasskeyRegistered
                        ? 'Passkey is active'
                        : 'Tap to register a passkey')
                    : 'Not supported on this device',
                value: _isPasskeyRegistered && _isPasskeySupported,
                onChanged: _isPasskeySupported ? _togglePasskey : (_) {},
              ),
              if (_isPasskeyRegistered)
                SettingsTile(
                  icon: AppIcons.trash,
                  title: 'Remove Passkey',
                  subtitle: 'Delete registered passkey',
                  textColor: AppColors.error,
                  iconColor: AppColors.error,
                  iconBackgroundColor:
                      AppColors.error.withValues(alpha: 0.1),
                  onTap: () => _togglePasskey(false),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Biometric Section
          const SettingsSectionHeader(title: 'Biometric Authentication'),
          SettingsCard(
            children: [
              SettingsSwitchTile(
                icon: AppIcons.lock,
                title: 'Enable Biometric',
                subtitle: _isBiometricAvailable
                    ? (_isBiometricEnabled
                        ? 'Biometric is active'
                        : 'Tap to enable biometric')
                    : 'Not available on this device',
                value: _isBiometricEnabled && _isBiometricAvailable,
                onChanged: _isBiometricAvailable ? _toggleBiometric : (_) {},
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.solanaPurple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.solanaPurple.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.solanaPurple,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'About Passkeys',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.solanaPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Passkeys provide secure, passwordless authentication using your device\'s built-in security. '
                  'They are more secure than passwords and work with Face ID, Touch ID, or device PIN.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
