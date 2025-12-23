import 'package:equatable/equatable.dart';
import '../../domain/entities/media.dart';

abstract class MediaState extends Equatable {
  const MediaState();

  @override
  List<Object?> get props => [];
}

class MediaInitial extends MediaState {
  const MediaInitial();
}

class MediaUploading extends MediaState {
  final double progress;
  final String fileName;

  const MediaUploading({
    required this.progress,
    required this.fileName,
  });

  @override
  List<Object?> get props => [progress, fileName];
}

class MediaUploadSuccess extends MediaState {
  final Media media;
  final String message;

  const MediaUploadSuccess({
    required this.media,
    this.message = 'Upload completed successfully',
  });

  @override
  List<Object?> get props => [media, message];
}

class MediaUploadError extends MediaState {
  final String message;

  const MediaUploadError(this.message);

  @override
  List<Object?> get props => [message];
}

class MediaUploadCancelled extends MediaState {
  const MediaUploadCancelled();
}
