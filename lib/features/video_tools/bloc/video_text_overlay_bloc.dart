import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit_config.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_text_overlay_event.dart';
part 'video_text_overlay_state.dart';

class VideoTextOverlayBloc
    extends Bloc<VideoTextOverlayEvent, VideoTextOverlayState> {
  VideoTextOverlayBloc() : super(const VideoTextOverlayState()) {
    on<VideoTextOverlayFilePicked>(_onFilePicked);
    on<VideoTextOverlayTextChanged>(_onTextChanged);
    on<VideoTextOverlayPositionChanged>(_onPositionChanged);
    on<VideoTextOverlayFontSizeChanged>(_onFontSizeChanged);
    on<VideoTextOverlayExecute>(_onExecute);
    on<VideoTextOverlayReset>(_onReset);
  }

  Future<void> _onFilePicked(
    VideoTextOverlayFilePicked event,
    Emitter<VideoTextOverlayState> emit,
  ) async {
    emit(state.copyWith(status: VideoTextOverlayStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoTextOverlayStatus.idle));
      return;
    }
    emit(state.copyWith(
      status: VideoTextOverlayStatus.idle,
      inputFile: File(result.files.first.path!),
    ));
  }

  void _onTextChanged(
    VideoTextOverlayTextChanged event,
    Emitter<VideoTextOverlayState> emit,
  ) {
    emit(state.copyWith(overlayText: event.text));
  }

  void _onPositionChanged(
    VideoTextOverlayPositionChanged event,
    Emitter<VideoTextOverlayState> emit,
  ) {
    emit(state.copyWith(position: event.position));
  }

  void _onFontSizeChanged(
    VideoTextOverlayFontSizeChanged event,
    Emitter<VideoTextOverlayState> emit,
  ) {
    emit(state.copyWith(fontSize: event.size));
  }

  Future<String?> _getAvailableFontPath() async {
    // 1. Try common paths first
    final commonPaths = [
      // Android
      '/system/fonts/Roboto-Regular.ttf',
      '/system/fonts/DroidSans.ttf',
      '/system/fonts/NotoSans-Regular.ttf',
      '/system/fonts/LiberationSans-Regular.ttf',
      // iOS
      '/System/Library/Fonts/Cache/Arial.ttf',
      '/System/Library/Fonts/Core/Arial.ttf',
      '/System/Library/Fonts/Core/Helvetica.ttf',
      '/System/Library/Fonts/AppFonts/Arial.ttf',
      '/System/Library/Fonts/Core/AppleSDGothicNeo.ttc',
    ];
    for (final path in commonPaths) {
      if (await File(path).exists()) {
        return path;
      }
    }

    // 2. Dynamic fallback: search in standard system directories
    final searchDirs = [
      '/system/fonts',
      '/System/Library/Fonts',
      '/System/Library/Fonts/Cache',
      '/System/Library/Fonts/Core',
    ];
    for (final dirPath in searchDirs) {
      final dir = Directory(dirPath);
      if (await dir.exists()) {
        try {
          final files = dir.listSync();
          for (final entity in files) {
            if (entity is File &&
                (entity.path.endsWith('.ttf') ||
                    entity.path.endsWith('.otf') ||
                    entity.path.endsWith('.ttc'))) {
              return entity.path;
            }
          }
        } catch (_) {
          // Ignore directory list permissions errors
        }
      }
    }
    return null;
  }

  Future<void> _onExecute(
    VideoTextOverlayExecute event,
    Emitter<VideoTextOverlayState> emit,
  ) async {
    if (!state.isReady) return;
    emit(state.copyWith(status: VideoTextOverlayStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final ext = p.extension(state.inputFile!.path);
      final suffix = const Uuid().v4().substring(0, 8);
      final outPath = p.join(tempDir.path, 'ptk_video', 'text_$suffix$ext');
      await Directory(p.dirname(outPath)).create(recursive: true);

      final fontPath = await _getAvailableFontPath();
      if (fontPath == null) {
        throw Exception('No system font found on the device');
      }

      // Register font directories for FFmpeg Kit
      final fontDir = p.dirname(fontPath);
      await FFmpegKitConfig.setFontDirectoryList([fontDir]);

      // Escape single-quotes in the text for ffmpeg drawtext filter
      final escapedText = state.overlayText.replaceAll("'", r"\'");
      final xy = state.position.toDrawtextXY();
      final fontSize = state.fontSize.toInt();
      final filter = "drawtext=fontfile='$fontPath':text='$escapedText':$xy:fontsize=$fontSize:fontcolor=white:box=1:boxcolor=black@0.5:boxborderw=5";

      final session = await FFmpegKit.execute(
        '-i "${state.inputFile!.path}" -vf "$filter" -codec:a copy "$outPath"',
      );
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        throw Exception('FFmpeg text overlay failed');
      }

      emit(state.copyWith(
        status: VideoTextOverlayStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoTextOverlayStatus.failure,
        errorMessage: 'Text overlay failed: $e',
      ));
    }
  }

  void _onReset(
      VideoTextOverlayReset event, Emitter<VideoTextOverlayState> emit) {
    emit(const VideoTextOverlayState());
  }
}
