import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/media.dart';

part 'media_model.g.dart';

/// Media data model for API responses
@JsonSerializable()
class MediaModel {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'message_id')
  final String? messageId;
  final String type;
  @JsonKey(name: 'file_name')
  final String fileName;
  @JsonKey(name: 'file_size')
  final int fileSize;
  @JsonKey(name: 'mime_type')
  final String mimeType;
  final String url;
  @JsonKey(name: 'thumbnail_url')
  final String? thumbnailUrl;
  final Map<String, dynamic>? metadata;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  MediaModel({
    required this.id,
    required this.userId,
    this.messageId,
    required this.type,
    required this.fileName,
    required this.fileSize,
    required this.mimeType,
    required this.url,
    this.thumbnailUrl,
    this.metadata,
    required this.createdAt,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) =>
      _$MediaModelFromJson(json);

  Map<String, dynamic> toJson() => _$MediaModelToJson(this);

  // Convert to domain entity
  Media toEntity() {
    return Media(
      id: id,
      userId: userId,
      messageId: messageId,
      type: _parseMediaType(type),
      fileName: fileName,
      fileSize: fileSize,
      mimeType: mimeType,
      url: url,
      thumbnailUrl: thumbnailUrl,
      metadata: metadata,
      createdAt: createdAt,
    );
  }

  // Convert from domain entity
  factory MediaModel.fromEntity(Media media) {
    return MediaModel(
      id: media.id,
      userId: media.userId,
      messageId: media.messageId,
      type: media.type.name,
      fileName: media.fileName,
      fileSize: media.fileSize,
      mimeType: media.mimeType,
      url: media.url,
      thumbnailUrl: media.thumbnailUrl,
      metadata: media.metadata,
      createdAt: media.createdAt,
    );
  }

  static MediaType _parseMediaType(String type) {
    switch (type.toLowerCase()) {
      case 'image':
        return MediaType.image;
      case 'video':
        return MediaType.video;
      case 'audio':
        return MediaType.audio;
      case 'voice':
        return MediaType.voice;
      case 'document':
        return MediaType.document;
      default:
        return MediaType.document;
    }
  }
}
