import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/constants/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:sotalk/core/theme/app_theme.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/widgets/profile/profile_avatar_shimmer.dart';
import '../../../../core/widgets/profile/profile_input_shimmer.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../core/widgets/adaptive/adaptive_loading.dart';
import 'package:sotalk/injection.dart';

import '../bloc/user_bloc.dart';
import '../bloc/user_event.dart';
import '../bloc/user_state.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _displayNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _saveProfile(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    context.read<UserBloc>().add(
      UpdateUserProfileEvent(
        username: _usernameController.text.isEmpty
            ? null
            : _usernameController.text,
        displayName: _displayNameController.text.isEmpty
            ? null
            : _displayNameController.text,
        bio: _bioController.text.isEmpty ? null : _bioController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<UserBloc>()..add(const LoadUserProfileEvent()),
      child: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserProfileUpdated) {
            CompactToast.success(context, message: state.message);
            context.pop();
          } else if (state is UserError) {
            CompactToast.error(context, message: state.message);
          }
        },
        builder: (context, state) {
          if (state is UserProfileLoading) {
            return AdaptiveScaffold(
              title: 'Edit Profile',
              body: _buildShimmerLoading(theme),
            );
          }

          if (state is UserProfileLoaded) {
            final profile = state.profile;
            _usernameController.text = profile.username;
            _bioController.text = profile.bio ?? '';
          }

          final isUpdating = state is UserProfileUpdating;

          return AdaptiveScaffold(
            title: 'Edit Profile',
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: AppButton(
                  onPressed: isUpdating ? null : () => _saveProfile(context),
                  size: AppButtonSize.small,
                  child: isUpdating
                      ? const AdaptiveLoading(
                          size: 16,
                          strokeWidth: 2,
                        )
                      : const Text('Save'),
                ),
              ),
            ],
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Profile Picture Section
                  if (state is UserProfileLoaded)
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  gradient: AppColors.solanaGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.solanaPurple.withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(3),
                                child: CircleAvatar(
                                  radius: 50,
                                  backgroundColor: theme.colorScheme.surface,
                                  backgroundImage: state.profile.avatar != null
                                      ? NetworkImage(state.profile.avatar!)
                                      : null,
                                  child: state.profile.avatar == null
                                      ? const AppSvgIcon(
                                          iconName: AppIcons.user,
                                          size: 48,
                                          color: AppColors.solanaPurple,
                                        )
                                      : null,
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: AppColors.solanaGradient,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: theme.colorScheme.surface,
                                      width: 3,
                                    ),
                                  ),
                                  child: IconButton(
                                    icon: const AppSvgIcon(
                                      iconName: AppIcons.camera,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      CompactToast.info(
                                        context,
                                        message: 'Image upload coming soon',
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          AppSpacing.gapV12,
                          Text(
                            state.profile.walletAddress,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                  AppSpacing.gapV32,

                  // Form Fields
                  _buildSectionHeader(theme, 'Basic Information'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdaptiveTextField(
                          controller: _usernameController,
                          placeholder: 'Enter username',
                          label: 'Username',
                          helperText: '3-20 characters (letters, numbers, underscore)',
                        ),
                        AppSpacing.gapV16,
                      ],
                    ),
                  ),

                  AppSpacing.gapV16,

                  _buildSectionHeader(theme, 'About'),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdaptiveTextField(
                          controller: _bioController,
                          placeholder: 'Tell us about yourself',
                          label: 'Bio',
                          minLines: 3,
                          maxLines: 5,
                          maxLength: 150,
                          showCharacterCount: true,
                        ),
                      ],
                    ),
                  ),

                  AppSpacing.gapV32,
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildShimmerLoading(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile avatar shimmer
        const ProfileAvatarShimmer(),

        AppSpacing.gapV32,

        // Basic Information section
        _buildSectionHeader(theme, 'Basic Information'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProfileInputShimmer(hasHelperText: true),
              AppSpacing.gapV16,
              const ProfileInputShimmer(hasHelperText: true),
            ],
          ),
        ),

        AppSpacing.gapV16,

        // About section
        _buildSectionHeader(theme, 'About'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: const ProfileInputShimmer(
            hasHelperText: false,
            isTextArea: true,
          ),
        ),

        AppSpacing.gapV32,
      ],
    );
  }
}
