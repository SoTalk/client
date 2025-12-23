import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:sotalk/core/errors/failures.dart';

import '../../domain/entities/media.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/media_api.dart';

@LazySingleton(as: MediaRepository)
class MediaRepositoryImpl implements MediaRepository {
  final MediaApi api;

  MediaRepositoryImpl(this.api);

  @override
  Future<Either<Failure, Media>> uploadImage({
    required File file,
    String? messageId,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final result = await api.uploadImage(
        file: file,
        messageId: messageId,
        onSendProgress: onProgress != null
            ? (sent, total) => onProgress(sent / total)
            : null,
      );
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to upload image',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Media>> uploadVideo({
    required File file,
    String? messageId,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final result = await api.uploadVideo(
        file: file,
        messageId: messageId,
        onSendProgress: onProgress != null
            ? (sent, total) => onProgress(sent / total)
            : null,
      );
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to upload video',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Media>> uploadDocument({
    required File file,
    String? messageId,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final result = await api.uploadDocument(
        file: file,
        messageId: messageId,
        onSendProgress: onProgress != null
            ? (sent, total) => onProgress(sent / total)
            : null,
      );
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to upload document',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Media>> uploadVoice({
    required File file,
    String? messageId,
    int? duration,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final result = await api.uploadVoice(
        file: file,
        messageId: messageId,
        duration: duration,
        onSendProgress: onProgress != null
            ? (sent, total) => onProgress(sent / total)
            : null,
      );
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to upload voice message',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Media>> getMedia({
    required String mediaId,
  }) async {
    try {
      final result = await api.getMedia(mediaId);
      return Right(result.toEntity());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to get media',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMedia({
    required String mediaId,
  }) async {
    try {
      await api.deleteMedia(mediaId);
      return const Right(null);
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to delete media',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Media>>> getMediaForMessage({
    required String messageId,
  }) async {
    try {
      final result = await api.getMediaForMessage(messageId);
      return Right(result.map((model) => model.toEntity()).toList());
    } on DioException catch (e) {
      return Left(ServerFailure(
        e.response?.data['error'] ?? 'Failed to get media for message',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
