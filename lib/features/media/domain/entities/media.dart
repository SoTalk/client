import 'package:equatable/equatable.dart';

enum MediaType {
  image,
  video,
  audio,
  document,
  voice,
}

class Media extends Equatable {
  final String id;
  final String userId;
  final String? messageId;
  final MediaType type;
  final String fileName;
  final int fileSize;
  final String mimeType;
  final String url;
  final String? thumbnailUrl;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  const Media({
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

  @override
  List<Object?> get props => [
        id,
        userId,
        messageId,
        type,
        fileName,
        fileSize,
        mimeType,
        url,
        thumbnailUrl,
        metadata,
        createdAt,
      ];

  Media copyWith({
    String? id,
    String? userId,
    String? messageId,
    MediaType? type,
    String? fileName,
    int? fileSize,
    String? mimeType,
    String? url,
    String? thumbnailUrl,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) {
    return Media(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      messageId: messageId ?? this.messageId,
      type: type ?? this.type,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Get file size in readable format
  String get fileSizeFormatted {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  // Check if media is image
  bool get isImage => type == MediaType.image;

  // Check if media is video
  bool get isVideo => type == MediaType.video;

  // Check if media is audio/voice
  bool get isAudio => type == MediaType.audio || type == MediaType.voice;

  // Check if media is document
  bool get isDocument => type == MediaType.document;
}
