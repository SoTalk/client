import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:sotalk/core/errors/failures.dart';
import '../entities/media.dart';

abstract class MediaRepository {
  /// Upload an image
  Future<Either<Failure, Media>> uploadImage({
    required File file,
    String? messageId,
    void Function(double progress)? onProgress,
  });

  /// Upload a video
  Future<Either<Failure, Media>> uploadVideo({
    required File file,
    String? messageId,
    void Function(double progress)? onProgress,
  });

  /// Upload a document
  Future<Either<Failure, Media>> uploadDocument({
    required File file,
    String? messageId,
    void Function(double progress)? onProgress,
  });

  /// Upload a voice message
  Future<Either<Failure, Media>> uploadVoice({
    required File file,
    String? messageId,
    int? duration,
    void Function(double progress)? onProgress,
  });

  /// Get media by ID
  Future<Either<Failure, Media>> getMedia({
    required String mediaId,
  });

  /// Delete media
  Future<Either<Failure, void>> deleteMedia({
    required String mediaId,
  });

  /// Get media for a message
  Future<Either<Failure, List<Media>>> getMediaForMessage({
    required String messageId,
  });
}
