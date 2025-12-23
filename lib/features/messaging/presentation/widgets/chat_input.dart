import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:compact_toast/compact_toast.dart';
import 'package:compact_dialog/compact_dialog.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_svg_icon.dart';
import '../../../../injection.dart';
import '../../../media/presentation/bloc/media_bloc.dart';
import '../../../media/presentation/bloc/media_event.dart';
import '../../../media/presentation/bloc/media_state.dart';
import '../../../media/presentation/widgets/upload_progress.dart';
import '../../domain/entities/message.dart';
import 'reply_widget.dart';

/// Chat input widget - allows users to type and send messages
class ChatInput extends StatefulWidget {
  final String conversationId;
  final void Function(String content, {String? replyToId}) onSend;
  final VoidCallback onTypingStart;
  final VoidCallback onTypingStop;
  final Message? replyingTo;
  final VoidCallback? onCancelReply;

  const ChatInput({
    super.key,
    required this.conversationId,
    required this.onSend,
    required this.onTypingStart,
    required this.onTypingStop,
    this.replyingTo,
    this.onCancelReply,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isTyping = false;
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;

    if (hasText && !_isTyping) {
      // User started typing
      setState(() {
        _isTyping = true;
      });
      widget.onTypingStart();
    } else if (!hasText && _isTyping) {
      // User cleared text
      setState(() {
        _isTyping = false;
      });
      widget.onTypingStop();
    }

    // Reset typing timer
    _typingTimer?.cancel();
    if (hasText) {
      _typingTimer = Timer(const Duration(seconds: 3), () {
        if (_isTyping) {
          setState(() {
            _isTyping = false;
          });
          widget.onTypingStop();
        }
      });
    }
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    widget.onSend(text, replyToId: widget.replyingTo?.id);
    _controller.clear();

    // Cancel reply after sending
    if (widget.replyingTo != null && widget.onCancelReply != null) {
      widget.onCancelReply!();
    }

    if (_isTyping) {
      setState(() {
        _isTyping = false;
      });
      widget.onTypingStop();
    }
  }

  void _showAttachmentOptions(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (modalContext) => BlocProvider(
        create: (_) => getIt<MediaBloc>(),
        child: BlocListener<MediaBloc, MediaState>(
          listener: (context, state) {
            if (state is MediaUploadSuccess) {
              Navigator.pop(modalContext);
              CompactToast.success(
                context,
                message: 'Upload complete: ${state.media.fileName}',
              );
            } else if (state is MediaUploadError) {
              CompactToast.error(
                context,
                message: 'Upload failed: ${state.message}',
              );
            }
          },
          child: BlocBuilder<MediaBloc, MediaState>(
            builder: (context, state) {
              if (state is MediaUploading) {
                return Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: UploadProgress(
                        progress: state.progress,
                        fileName: state.fileName,
                        onCancel: () {
                          context.read<MediaBloc>().add(
                            const CancelUploadEvent(),
                          );
                          Navigator.pop(modalContext);
                        },
                      ),
                    ),
                  ),
                );
              }

              return Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Handle bar
                        Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Title
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppColors.solanaGradient,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const AppSvgIcon(
                                iconName: AppIcons.attach,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Send Attachment',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Grid of options - Compact
                        GridView.count(
                          crossAxisCount: 4,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.0,
                          children: [
                            _buildGridOption(
                              context: modalContext,
                              theme: theme,
                              icon: AppIcons.image,
                              label: 'Gallery',
                              color: AppColors.solanaPurple,
                              onTap: () {
                                Navigator.pop(modalContext);
                                _pickImage(context);
                              },
                            ),
                            _buildGridOption(
                              context: modalContext,
                              theme: theme,
                              icon: AppIcons.camera,
                              label: 'Camera',
                              color: const Color(0xFF9945FF),
                              onTap: () {
                                Navigator.pop(modalContext);
                                _pickImage(context);
                              },
                            ),
                            _buildGridOption(
                              context: modalContext,
                              theme: theme,
                              icon: AppIcons.file,
                              label: 'Document',
                              color: const Color(0xFF4285F4),
                              onTap: () {
                                Navigator.pop(modalContext);
                                _pickDocument(context);
                              },
                            ),
                            _buildGridOption(
                              context: modalContext,
                              theme: theme,
                              icon: AppIcons.banknote,
                              label: 'Payment',
                              color: const Color(0xFF14F195),
                              onTap: () {
                                Navigator.pop(modalContext);
                                context.push(
                                  '/payment/send?conversation_id=${widget.conversationId}&recipient_id=test-recipient&recipient_name=User',
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGridOption({
    required BuildContext context,
    required ThemeData theme,
    required String icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AppSvgIcon(iconName: icon, size: 20, color: color),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    final result = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (result != null) {
      _uploadMedia(context, File(result.path), isImage: true);
    }
  }

  Future<void> _pickDocument(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
    );

    if (result != null && result.files.single.path != null) {
      _uploadMedia(context, File(result.files.single.path!), isImage: false);
    }
  }

  void _uploadMedia(BuildContext context, File file, {required bool isImage}) {
    final mediaBloc = getIt<MediaBloc>();

    if (isImage) {
      mediaBloc.add(UploadImageEvent(file: file));
    } else {
      mediaBloc.add(UploadDocumentEvent(file: file));
    }

    // Show upload dialog
    CompactDialog.showCustom(
      context: context,
      title: 'Uploading ${isImage ? 'Image' : 'Document'}',
      content: BlocProvider.value(
        value: mediaBloc,
        child: BlocListener<MediaBloc, MediaState>(
          listener: (context, state) {
            if (state is MediaUploadSuccess) {
              Navigator.pop(context);
              CompactToast.success(
                context,
                message: 'Upload complete: ${state.media.fileName}',
              );
            } else if (state is MediaUploadError) {
              Navigator.pop(context);
              CompactToast.error(
                context,
                message: 'Upload failed: ${state.message}',
              );
            }
          },
          child: BlocBuilder<MediaBloc, MediaState>(
            builder: (context, state) {
              if (state is MediaUploading) {
                return UploadProgress(
                  progress: state.progress,
                  fileName: state.fileName,
                  onCancel: () {
                    context.read<MediaBloc>().add(const CancelUploadEvent());
                    Navigator.pop(context);
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      barrierDismissible: false,
      showCloseButton: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasText = _controller.text.trim().isNotEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Reply widget
        if (widget.replyingTo != null)
          ReplyWidget(
            replyingTo: widget.replyingTo!,
            onCancel: widget.onCancelReply!,
          ),
        // Input field - Modern & Compact
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Attachment button - Compact & Modern
                _buildIconButton(
                  theme: theme,
                  icon: AppIcons.attach,
                  onTap: () => _showAttachmentOptions(context),
                  size: 38,
                ),
                const SizedBox(width: 8),
                // Text input field - Professional styling
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 100),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: theme.colorScheme.outline.withValues(alpha: 0.1),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            maxLines: null,
                            minLines: 1,
                            textInputAction: TextInputAction.newline,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              letterSpacing: -0.2,
                            ),
                            decoration: InputDecoration(
                              fillColor: Colors.transparent,
                              hintText: 'Type a message...',
                              hintStyle: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.4),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              isDense: true,
                            ),
                            onSubmitted: (_) {
                              if (hasText) _sendMessage();
                            },
                          ),
                        ),
                        // Camera button - Only shown when empty
                        if (!hasText)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _pickImage(context),
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  child: AppSvgIcon(
                                    iconName: AppIcons.camera,
                                    size: 20,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Send/Voice button - Smooth animation
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutBack,
                        ),
                      ),
                      child: child,
                    );
                  },
                  child: hasText
                      ? _buildSendButton(theme)
                      : _buildVoiceButton(theme),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Build compact icon button
  Widget _buildIconButton({
    required ThemeData theme,
    required String icon,
    required VoidCallback onTap,
    double size = 38,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(size / 2),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: AppSvgIcon(
              iconName: icon,
              size: 20,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSendButton(ThemeData theme) {
    return Material(
      key: const ValueKey('send'),
      color: Colors.transparent,
      child: InkWell(
        onTap: _sendMessage,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            gradient: AppColors.solanaGradient,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: AppSvgIcon(
              iconName: AppIcons.send,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceButton(ThemeData theme) {
    return Material(
      key: const ValueKey('voice'),
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          CompactToast.info(context, message: 'Voice recording coming soon');
        },
        borderRadius: BorderRadius.circular(19),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: AppSvgIcon(
              iconName: AppIcons.mic,
              size: 20,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }
}
