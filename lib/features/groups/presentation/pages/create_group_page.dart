import 'package:flutter/material.dart';
import 'package:sotalk/core/widgets/app_badge.dart';
import 'package:sotalk/core/widgets/app_button.dart';
import 'package:sotalk/core/widgets/app_card.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../core/constants/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:compact_toast/compact_toast.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/adaptive/adaptive_text_field.dart';
import '../../../../core/widgets/adaptive/adaptive_scaffold.dart';
import '../../../../injection.dart';
import '../bloc/group_bloc.dart';
import '../bloc/group_event.dart';
import '../bloc/group_state.dart';

class CreateGroupPage extends StatefulWidget {
  const CreateGroupPage({super.key});

  @override
  State<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends State<CreateGroupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  int _maxMembers = 256;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context) {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<GroupBloc>().add(
        CreateGroupEvent(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          maxMembers: _maxMembers,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocProvider(
      create: (_) => getIt<GroupBloc>(),
      child: AdaptiveScaffold(
        title: 'Create Group',
        body: BlocListener<GroupBloc, GroupState>(
          listener: (context, state) {
            if (state is GroupCreated) {
              CompactToast.success(
                context,
                message: 'Group created successfully',
              );
              // Pop back to conversations page
              // The conversations page will auto-refresh when it comes back into view
              context.pop();
            } else if (state is GroupError) {
              CompactToast.error(context, message: state.message);
            }
          },
          child: BlocBuilder<GroupBloc, GroupState>(
            builder: (context, state) {
              final isLoading = state is GroupLoading;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Group avatar placeholder
                      Center(
                        child: Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.solanaGradient.scale(0.3),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.solanaPurple.withValues(
                                      alpha: 0.3,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const AppSvgIcon(
                                iconName: AppIcons.users,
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
                                  gradient: AppColors.solanaGradient,
                                ),
                                child: const AppSvgIcon(
                                  iconName: AppIcons.camera,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapV32,

                      // Group name
                      AdaptiveTextField(
                        controller: _nameController,
                        placeholder: 'Enter group name',
                        label: 'Group Name',
                        enabled: !isLoading,
                        prefix: const AppSvgIcon(iconName: AppIcons.users, size: 18),
                      ),
                      AppSpacing.gapV20,

                      // Description
                      AdaptiveTextField(
                        controller: _descriptionController,
                        placeholder: 'Enter group description',
                        label: 'Description (Optional)',
                        maxLines: 3,
                        enabled: !isLoading,
                        prefix: const AppSvgIcon(iconName: AppIcons.fileText, size: 18),
                      ),
                      AppSpacing.gapV20,

                      // Max members card
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    AppSvgIcon(
                                      iconName: AppIcons.userPlus,
                                      size: 18,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Max Members',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                AppBadge(
                                  backgroundColor: AppColors.solanaPurple
                                      .withValues(alpha: 0.1),
                                  child: Text(
                                    '$_maxMembers',
                                    style: const TextStyle(
                                      color: AppColors.solanaPurple,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Slider(
                              value: _maxMembers.toDouble(),
                              min: 10,
                              max: 500,
                              divisions: 49,
                              activeColor: AppColors.solanaPurple,
                              onChanged: isLoading
                                  ? null
                                  : (value) {
                                      setState(() {
                                        _maxMembers = value.toInt();
                                      });
                                    },
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapV32,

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
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AppSvgIcon(
                                      iconName: AppIcons.check,
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Create Group'),
                                  ],
                                ),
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
