import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptk_app/features/video_tools/bloc/video_text_overlay_bloc.dart';

void main() {
  group('VideoTextOverlayBloc', () {
    test('initial state has correct defaults', () {
      final bloc = VideoTextOverlayBloc();
      expect(bloc.state.status, VideoTextOverlayStatus.idle);
      expect(bloc.state.overlayText, '');
      expect(bloc.state.position, VideoTextPosition.bottomCenter);
      expect(bloc.state.fontSize, 32.0);
      expect(bloc.state.inputFile, isNull);
      expect(bloc.state.outputFile, isNull);
      expect(bloc.state.errorMessage, isNull);
      expect(bloc.state.hasInput, false);
      expect(bloc.state.isReady, false);
    });

    blocTest<VideoTextOverlayBloc, VideoTextOverlayState>(
      'VideoTextOverlayTextChanged updates text',
      build: () => VideoTextOverlayBloc(),
      act: (bloc) => bloc.add(const VideoTextOverlayTextChanged('Hello World')),
      expect: () => [
        isA<VideoTextOverlayState>().having((s) => s.overlayText, 'overlayText', 'Hello World'),
      ],
    );

    blocTest<VideoTextOverlayBloc, VideoTextOverlayState>(
      'VideoTextOverlayPositionChanged updates position',
      build: () => VideoTextOverlayBloc(),
      act: (bloc) => bloc.add(const VideoTextOverlayPositionChanged(VideoTextPosition.topLeft)),
      expect: () => [
        isA<VideoTextOverlayState>().having((s) => s.position, 'position', VideoTextPosition.topLeft),
      ],
    );

    blocTest<VideoTextOverlayBloc, VideoTextOverlayState>(
      'VideoTextOverlayFontSizeChanged updates font size',
      build: () => VideoTextOverlayBloc(),
      act: (bloc) => bloc.add(const VideoTextOverlayFontSizeChanged(24.0)),
      expect: () => [
        isA<VideoTextOverlayState>().having((s) => s.fontSize, 'fontSize', 24.0),
      ],
    );

    blocTest<VideoTextOverlayBloc, VideoTextOverlayState>(
      'VideoTextOverlayReset restores initial defaults',
      build: () => VideoTextOverlayBloc(),
      seed: () => const VideoTextOverlayState(
        status: VideoTextOverlayStatus.success,
        overlayText: 'Custom Text',
        position: VideoTextPosition.topRight,
        fontSize: 40.0,
      ),
      act: (bloc) => bloc.add(const VideoTextOverlayReset()),
      expect: () => [
        const VideoTextOverlayState(),
      ],
    );
  });
}
