import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/media_model.dart';

/// Media API endpoints with multipart upload support
@lazySingleton
class MediaApi {
  final Dio _dio;

  MediaApi(this._dio);

  /// Upload image
  /// POST /api/v1/media/upload
  Future<MediaModel> uploadImage({
    required File file,
    String? messageId,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
      'type': 'image',
      if (messageId != null) 'message_id': messageId,
    });

    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/media/upload',
      data: formData,
      onSendProgress: onSendProgress,
    );

    return MediaModel.fromJson(response.data);
  }

  /// Upload video
  /// POST /api/v1/media/upload
  Future<MediaModel> uploadVideo({
    required File file,
    String? messageId,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
      'type': 'video',
      if (messageId != null) 'message_id': messageId,
    });

    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/media/upload',
      data: formData,
      onSendProgress: onSendProgress,
    );

    return MediaModel.fromJson(response.data);
  }

  /// Upload document
  /// POST /api/v1/media/upload
  Future<MediaModel> uploadDocument({
    required File file,
    String? messageId,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
      'type': 'document',
      if (messageId != null) 'message_id': messageId,
    });

    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/media/upload',
      data: formData,
      onSendProgress: onSendProgress,
    );

    return MediaModel.fromJson(response.data);
  }

  /// Upload voice message
  /// POST /api/v1/media/upload
  Future<MediaModel> uploadVoice({
    required File file,
    String? messageId,
    int? duration,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
      'type': 'voice',
      if (messageId != null) 'message_id': messageId,
      if (duration != null) 'duration': duration,
    });

    final response = await _dio.post(
      '${ApiConstants.apiBaseUrl}/media/upload',
      data: formData,
      onSendProgress: onSendProgress,
    );

    return MediaModel.fromJson(response.data);
  }

  /// Get media by ID
  /// GET /api/v1/media/{id}
  Future<MediaModel> getMedia(String mediaId) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/media/$mediaId',
    );
    return MediaModel.fromJson(response.data);
  }

  /// Delete media
  /// DELETE /api/v1/media/{id}
  Future<void> deleteMedia(String mediaId) async {
    await _dio.delete(
      '${ApiConstants.apiBaseUrl}/media/$mediaId',
    );
  }

  /// Get media for a message
  /// GET /api/v1/media?message_id={id}
  Future<List<MediaModel>> getMediaForMessage(String messageId) async {
    final response = await _dio.get(
      '${ApiConstants.apiBaseUrl}/media',
      queryParameters: {'message_id': messageId},
    );

    final data = response.data;
    // Backend might return {"media": [...]} or direct array
    final mediaList = data is Map<String, dynamic>
        ? (data['media'] as List?) ?? []
        : (data as List? ?? []);

    return mediaList.map((json) => MediaModel.fromJson(json)).toList();
  }
}
