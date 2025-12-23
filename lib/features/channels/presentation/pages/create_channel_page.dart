import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../bloc/channel_bloc.dart';
import '../bloc/channel_event.dart';
import '../bloc/channel_state.dart';

class CreateChannelPage extends StatefulWidget {
  const CreateChannelPage({super.key});

  @override
  State<CreateChannelPage> createState() => _CreateChannelPageState();
}

class _CreateChannelPageState extends State<CreateChannelPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isPublic = true;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<ChannelBloc>().add(
        CreateChannelEvent(
          name: _nameController.text.trim(),
          username: _usernameController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          isPublic: _isPublic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChannelBloc>(),
      child: AdaptiveScaffold(
        title: 'Create Channel',
        body: BlocListener<ChannelBloc, ChannelState>(
          listener: (context, state) {
            if (state is ChannelCreated) {
              CompactToast.success(
                context,
                message: 'Channel created successfully',
              );
              context.pop();
            } else if (state is ChannelError) {
              CompactToast.error(context, message: state.message);
            }
          },
          child: BlocBuilder<ChannelBloc, ChannelState>(
            builder: (context, state) {
              final isLoading = state is ChannelLoading;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Channel avatar placeholder
                      Center(
                        child: Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.solanaPurple.withValues(alpha: 0.1),
                              ),
                              child: const AppSvgIcon(iconName:
                                AppIcons.campaign,
                                size: 50,
                                color: AppColors.solanaPurple,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.solanaPurple,
                                ),
                                child: const AppSvgIcon(iconName:
                                  AppIcons.camera,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Channel name
                      AdaptiveTextField(
                        controller: _nameController,
                        placeholder: 'Enter channel name',
                        label: 'Channel Name',
                        enabled: !isLoading,
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Username
                      AdaptiveTextField(
                        controller: _usernameController,
                        placeholder: 'Enter unique username',
                        label: 'Username',
                        prefix: const AppSvgIcon(
                          iconName: AppIcons.alternateEmail,
                          size: 20,
                        ),
                        enabled: !isLoading,
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      AdaptiveTextField(
                        controller: _descriptionController,
                        placeholder: 'Enter channel description',
                        label: 'Description (Optional)',
                        maxLines: 3,
                        enabled: !isLoading,
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Public/Private toggle
                      SwitchListTile(
                        title: const Text('Public Channel'),
                        subtitle: Text(
                          _isPublic
                              ? 'Anyone can find and subscribe to this channel'
                              : 'Only people with a link can subscribe',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondaryDark,
                          ),
                        ),
                        value: _isPublic,
                        onChanged: isLoading
                            ? null
                            : (value) {
                                setState(() {
                                  _isPublic = value;
                                });
                              },
                      ),
                      const SizedBox(height: 32),

                      // Submit button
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
                              : const Text('Create Channel'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
