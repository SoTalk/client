import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../entities/media.dart';
import '../repositories/media_repository.dart';

@lazySingleton
class UploadVoice {
  final MediaRepository repository;

  UploadVoice(this.repository);

  Future<Either<Failure, Media>> call({
    required File file,
    String? messageId,
    int? duration,
    void Function(double progress)? onProgress,
  }) {
    return repository.uploadVoice(
      file: file,
      messageId: messageId,
      duration: duration,
      onProgress: onProgress,
    );
  }
}
