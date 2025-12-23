import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../entities/media.dart';
import '../repositories/media_repository.dart';

@lazySingleton
class UploadFile {
  final MediaRepository repository;

  UploadFile(this.repository);

  Future<Either<Failure, Media>> call({
    required File file,
    String? messageId,
    void Function(double progress)? onProgress,
  }) {
    return repository.uploadDocument(
      file: file,
      messageId: messageId,
      onProgress: onProgress,
    );
  }
}
