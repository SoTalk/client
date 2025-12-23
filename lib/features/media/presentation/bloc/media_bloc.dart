import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/upload_file.dart';
import '../../domain/usecases/upload_image.dart';
import '../../domain/usecases/upload_video.dart';
import '../../domain/usecases/upload_voice.dart';
import 'media_event.dart';
import 'media_state.dart';

@injectable
class MediaBloc extends Bloc<MediaEvent, MediaState> {
  final UploadImage uploadImage;
  final UploadVideo uploadVideo;
  final UploadFile uploadFile;
  final UploadVoice uploadVoice;

  MediaBloc({
    required this.uploadImage,
    required this.uploadVideo,
    required this.uploadFile,
    required this.uploadVoice,
  }) : super(const MediaInitial()) {
    on<UploadImageEvent>(_onUploadImage);
    on<UploadVideoEvent>(_onUploadVideo);
    on<UploadDocumentEvent>(_onUploadDocument);
    on<UploadVoiceEvent>(_onUploadVoice);
    on<CancelUploadEvent>(_onCancelUpload);
  }

  Future<void> _onUploadImage(
    UploadImageEvent event,
    Emitter<MediaState> emit,
  ) async {
    emit(MediaUploading(
      progress: 0.0,
      fileName: event.file.path.split('/').last,
    ));

    final result = await uploadImage(
      file: event.file,
      messageId: event.messageId,
      onProgress: (progress) {
        if (!isClosed) {
          emit(MediaUploading(
            progress: progress,
            fileName: event.file.path.split('/').last,
          ));
        }
      },
    );

    result.fold(
      (failure) => emit(MediaUploadError(failure.message)),
      (media) => emit(MediaUploadSuccess(media: media)),
    );
  }

  Future<void> _onUploadVideo(
    UploadVideoEvent event,
    Emitter<MediaState> emit,
  ) async {
    emit(MediaUploading(
      progress: 0.0,
      fileName: event.file.path.split('/').last,
    ));

    final result = await uploadVideo(
      file: event.file,
      messageId: event.messageId,
      onProgress: (progress) {
        if (!isClosed) {
          emit(MediaUploading(
            progress: progress,
            fileName: event.file.path.split('/').last,
          ));
        }
      },
    );

    result.fold(
      (failure) => emit(MediaUploadError(failure.message)),
      (media) => emit(MediaUploadSuccess(media: media)),
    );
  }

  Future<void> _onUploadDocument(
    UploadDocumentEvent event,
    Emitter<MediaState> emit,
  ) async {
    emit(MediaUploading(
      progress: 0.0,
      fileName: event.file.path.split('/').last,
    ));

    final result = await uploadFile(
      file: event.file,
      messageId: event.messageId,
      onProgress: (progress) {
        if (!isClosed) {
          emit(MediaUploading(
            progress: progress,
            fileName: event.file.path.split('/').last,
          ));
        }
      },
    );

    result.fold(
      (failure) => emit(MediaUploadError(failure.message)),
      (media) => emit(MediaUploadSuccess(media: media)),
    );
  }

  Future<void> _onUploadVoice(
    UploadVoiceEvent event,
    Emitter<MediaState> emit,
  ) async {
    emit(MediaUploading(
      progress: 0.0,
      fileName: event.file.path.split('/').last,
    ));

    final result = await uploadVoice(
      file: event.file,
      messageId: event.messageId,
      duration: event.duration,
      onProgress: (progress) {
        if (!isClosed) {
          emit(MediaUploading(
            progress: progress,
            fileName: event.file.path.split('/').last,
          ));
        }
      },
    );

    result.fold(
      (failure) => emit(MediaUploadError(failure.message)),
      (media) => emit(MediaUploadSuccess(media: media)),
    );
  }

  Future<void> _onCancelUpload(
    CancelUploadEvent event,
    Emitter<MediaState> emit,
  ) async {
    emit(const MediaUploadCancelled());
  }
}
