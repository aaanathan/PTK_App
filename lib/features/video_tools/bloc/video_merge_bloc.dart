import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'video_merge_event.dart';
part 'video_merge_state.dart';

class VideoMergeBloc extends Bloc<VideoMergeEvent, VideoMergeState> {
  VideoMergeBloc() : super(const VideoMergeState()) {
    on<VideoMergeFilesAdded>(_onFilesAdded);
    on<VideoMergeFileRemoved>(_onFileRemoved);
    on<VideoMergeReorder>(_onReorder);
    on<VideoMergeDurationChanged>(_onDurationChanged);
    on<VideoMergeExecute>(_onExecute);
    on<VideoMergeReset>(_onReset);
    on<VideoMergeTransitionTypeChanged>(_onTransitionTypeChanged);
    on<VideoMergeTransitionDurationChanged>(_onTransitionDurationChanged);
  }

  Future<void> _onFilesAdded(
    VideoMergeFilesAdded event,
    Emitter<VideoMergeState> emit,
  ) async {
    emit(state.copyWith(status: VideoMergeStatus.loading));
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mkv', 'avi', 'mov', 'webm'],
      allowMultiple: true,
    );
    if (result == null || result.files.isEmpty) {
      emit(state.copyWith(status: VideoMergeStatus.idle));
      return;
    }
    final newFiles = result.files
        .where((f) => f.path != null)
        .map((f) => File(f.path!))
        .toList();

    final newSegments = <VideoSegment>[];
    for (final file in newFiles) {
      Duration? duration;
      bool hasAudio = false;
      try {
        final session = await FFprobeKit.getMediaInformation(file.path);
        final info = session.getMediaInformation();
        if (info != null) {
          final durationStr = info.getDuration();
          if (durationStr != null) {
            final secs = double.tryParse(durationStr) ?? 0.0;
            duration = Duration(milliseconds: (secs * 1000).toInt());
          }
          final streams = info.getStreams();
          for (final stream in streams) {
            if (stream.getType() == 'audio') {
              hasAudio = true;
              break;
            }
          }
        }
      } catch (_) {}
      newSegments.add(VideoSegment(file: file, duration: duration, hasAudio: hasAudio));
    }

    emit(state.copyWith(
      status: VideoMergeStatus.idle,
      inputFiles: [...state.inputFiles, ...newSegments],
    ));
  }

  void _onFileRemoved(
    VideoMergeFileRemoved event,
    Emitter<VideoMergeState> emit,
  ) {
    final updated = List<VideoSegment>.from(state.inputFiles)..removeAt(event.index);
    emit(state.copyWith(inputFiles: updated));
  }

  void _onReorder(
    VideoMergeReorder event,
    Emitter<VideoMergeState> emit,
  ) {
    final updated = List<VideoSegment>.from(state.inputFiles);
    var newIdx = event.newIndex;
    if (newIdx > event.oldIndex) newIdx--;
    final item = updated.removeAt(event.oldIndex);
    updated.insert(newIdx, item);
    emit(state.copyWith(inputFiles: updated));
  }

  void _onDurationChanged(
    VideoMergeDurationChanged event,
    Emitter<VideoMergeState> emit,
  ) {
    if (event.index < 0 || event.index >= state.inputFiles.length) return;
    final updated = List<VideoSegment>.from(state.inputFiles);
    updated[event.index] = updated[event.index].copyWith(
      startTime: event.startTime,
      endTime: event.endTime,
      clearEndTime: event.endTime == null,
    );
    emit(state.copyWith(inputFiles: updated));
  }

  Future<void> _onExecute(
    VideoMergeExecute event,
    Emitter<VideoMergeState> emit,
  ) async {
    if (!state.canMerge) return;
    emit(state.copyWith(status: VideoMergeStatus.processing));

    try {
      final tempDir = await getTemporaryDirectory();
      final suffix = const Uuid().v4().substring(0, 8);
      final videoDir = p.join(tempDir.path, 'ptk_video');
      await Directory(videoDir).create(recursive: true);
      final outPath = p.join(videoDir, 'merge_$suffix.mp4');

      // Normalization of video and audio inputs (decoding/rescaling)
      final inputs = <String>[];
      final videoNormalizations = <String>[];
      final audioNormalizations = <String>[];
      final segmentDurations = <double>[];

      for (int i = 0; i < state.inputFiles.length; i++) {
        final seg = state.inputFiles[i];
        final startSec = seg.startTime.inMilliseconds / 1000.0;
        final double dur = (seg.effectiveEndTime - seg.startTime).inMilliseconds / 1000.0;
        segmentDurations.add(dur);

        inputs.add('-ss $startSec');
        inputs.add('-t $dur');
        inputs.add('-i "${seg.file.path}"');

        // Standardize video: scale, pad, frame-rate and pixel format
        videoNormalizations.add('[$i:v]scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2,fps=30,format=yuv420p[v$i]');

        // Standardize audio: format to stereo 44.1kHz (inject silence if no audio is present)
        if (seg.hasAudio) {
          audioNormalizations.add('[$i:a]aformat=sample_rates=44100:channel_layouts=stereo[a$i]');
        } else {
          audioNormalizations.add('anullsrc=channel_layout=stereo:sample_rate=44100:duration=$dur[a$i]');
        }
      }

      final filterComplex = <String>[];
      filterComplex.addAll(videoNormalizations);
      filterComplex.addAll(audioNormalizations);

      if (state.transitionType == 'none') {
        // Standard concat filter without transitions (re-encodes to guarantee playability)
        final concatInputs = <String>[];
        for (int i = 0; i < state.inputFiles.length; i++) {
          concatInputs.add('[v$i][a$i]');
        }
        filterComplex.add('${concatInputs.join('')}concat=n=${state.inputFiles.length}:v=1:a=1[vtemp][atemp]');

        final filterStr = filterComplex.join(';');
        final inputStr = inputs.join(' ');

        final session = await FFmpegKit.execute(
          '$inputStr -filter_complex "$filterStr" -map "[vtemp]" -map "[atemp]" -c:v libx264 -preset superfast -pix_fmt yuv420p -movflags +faststart -c:a aac "$outPath"'
        );

        final returnCode = await session.getReturnCode();
        if (!ReturnCode.isSuccess(returnCode)) {
          final output = await session.getOutput();
          throw Exception('FFmpeg standard merge failed: $output');
        }
      } else {
        // Advanced merge with transitions and H.264/AAC re-encoding
        final int n = state.inputFiles.length;
        final double t = state.transitionDuration;

        String currentVideoLabel = 'v0';
        String currentAudioLabel = 'a0';
        double currentTotalDuration = segmentDurations[0];

        for (int i = 1; i < n; i++) {
          final nextVideoLabel = 'v$i';
          final nextAudioLabel = 'a$i';
          final nextDuration = segmentDurations[i];
          final videoOutLabel = 'vtemp${i - 1}';
          final audioOutLabel = 'atemp${i - 1}';
          final double offset = currentTotalDuration - t;

          // Chaining video transitions (xfade)
          filterComplex.add('[$currentVideoLabel][$nextVideoLabel]xfade=transition=${state.transitionType}:duration=$t:offset=$offset[$videoOutLabel]');

          // Chaining audio crossfades (acrossfade)
          filterComplex.add('[$currentAudioLabel][$nextAudioLabel]acrossfade=d=$t[$audioOutLabel]');

          currentVideoLabel = videoOutLabel;
          currentAudioLabel = audioOutLabel;
          currentTotalDuration = currentTotalDuration + nextDuration - t;
        }

        final filterStr = filterComplex.join(';');
        final inputStr = inputs.join(' ');

        final session = await FFmpegKit.execute(
          '$inputStr -filter_complex "$filterStr" -map "[$currentVideoLabel]" -map "[$currentAudioLabel]" -c:v libx264 -preset superfast -pix_fmt yuv420p -movflags +faststart -c:a aac "$outPath"'
        );

        final returnCode = await session.getReturnCode();
        if (!ReturnCode.isSuccess(returnCode)) {
          final output = await session.getOutput();
          throw Exception('FFmpeg transition merge failed: $output');
        }
      }

      emit(state.copyWith(
        status: VideoMergeStatus.success,
        outputFile: File(outPath),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: VideoMergeStatus.failure,
        errorMessage: 'Merge failed: $e',
      ));
    }
  }

  void _onReset(VideoMergeReset event, Emitter<VideoMergeState> emit) {
    emit(const VideoMergeState());
  }

  void _onTransitionTypeChanged(
    VideoMergeTransitionTypeChanged event,
    Emitter<VideoMergeState> emit,
  ) {
    emit(state.copyWith(transitionType: event.transitionType));
  }

  void _onTransitionDurationChanged(
    VideoMergeTransitionDurationChanged event,
    Emitter<VideoMergeState> emit,
  ) {
    emit(state.copyWith(transitionDuration: event.transitionDuration));
  }
}
