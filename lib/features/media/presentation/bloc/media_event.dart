import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class MediaEvent extends Equatable {
  const MediaEvent();

  @override
  List<Object?> get props => [];
}

class UploadImageEvent extends MediaEvent {
  final File file;
  final String? messageId;

  const UploadImageEvent({
    required this.file,
    this.messageId,
  });

  @override
  List<Object?> get props => [file, messageId];
}

class UploadVideoEvent extends MediaEvent {
  final File file;
  final String? messageId;

  const UploadVideoEvent({
    required this.file,
    this.messageId,
  });

  @override
  List<Object?> get props => [file, messageId];
}

class UploadDocumentEvent extends MediaEvent {
  final File file;
  final String? messageId;

  const UploadDocumentEvent({
    required this.file,
    this.messageId,
  });

  @override
  List<Object?> get props => [file, messageId];
}

class UploadVoiceEvent extends MediaEvent {
  final File file;
  final String? messageId;
  final int? duration;

  const UploadVoiceEvent({
    required this.file,
    this.messageId,
    this.duration,
  });

  @override
  List<Object?> get props => [file, messageId, duration];
}

class CancelUploadEvent extends MediaEvent {
  const CancelUploadEvent();
}
