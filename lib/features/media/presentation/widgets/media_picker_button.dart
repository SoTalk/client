import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sotalk/core/constants/app_icons.dart';
import 'package:sotalk/core/widgets/app_svg_icon.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

enum MediaPickerType { image, video, document, all }

class MediaPickerButton extends StatelessWidget {
  final MediaPickerType type;
  final Function(File file) onFilePicked;
  final Widget? child;
  final bool enabled;

  const MediaPickerButton({
    super.key,
    required this.type,
    required this.onFilePicked,
    this.child,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: child ?? const AppSvgIcon(iconName: AppIcons.attachFile),
      onPressed: enabled ? () => _pickMedia(context) : null,
    );
  }

  Future<void> _pickMedia(BuildContext context) async {
    switch (type) {
      case MediaPickerType.image:
        await _pickImage(context);
        break;
      case MediaPickerType.video:
        await _pickVideo(context);
        break;
      case MediaPickerType.document:
        await _pickDocument(context);
        break;
      case MediaPickerType.all:
        await _showPickerOptions(context);
        break;
    }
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
      onFilePicked(File(result.path));
    }
  }

  Future<void> _pickVideo(BuildContext context) async {
    final picker = ImagePicker();
    final result = await picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 5),
    );

    if (result != null) {
      onFilePicked(File(result.path));
    }
  }

  Future<void> _pickDocument(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
    );

    if (result != null && result.files.single.path != null) {
      onFilePicked(File(result.files.single.path!));
    }
  }

  Future<void> _showPickerOptions(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const AppSvgIcon(iconName:
                AppIcons.photoLibrary,
                color: AppColors.solanaPurple,
              ),
              title: Text(
                'Photo',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimaryDark,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context);
              },
            ),
            ListTile(
              leading: const AppSvgIcon(iconName:
                AppIcons.video,
                color: AppColors.solanaPurple,
              ),
              title: Text(
                'Video',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimaryDark,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickVideo(context);
              },
            ),
            ListTile(
              leading: const AppSvgIcon(iconName:
                AppIcons.insertDriveFile,
                color: AppColors.solanaPurple,
              ),
              title: Text(
                'Document',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimaryDark,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickDocument(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
