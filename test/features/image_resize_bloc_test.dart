import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ptk_app/features/image_tools/bloc/image_resize_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ImageResizeBloc', () {
    test('initial state has correct defaults', () {
      final bloc = ImageResizeBloc();
      expect(bloc.state.status, ImageResizeStatus.idle);
      expect(bloc.state.preset, ResizePreset.custom);
      expect(bloc.state.lockAspect, true);
      expect(bloc.state.targetWidth, null);
      expect(bloc.state.targetHeight, null);
    });

    blocTest<ImageResizeBloc, ImageResizeState>(
      'ImageResizePresetChanged updates state dimensions and locks correctly',
      build: () => ImageResizeBloc(),
      act: (bloc) => bloc.add(const ImageResizePresetChanged(ResizePreset.indianPassport)),
      expect: () => [
        isA<ImageResizeState>()
            .having((s) => s.preset, 'preset', ResizePreset.indianPassport)
            .having((s) => s.targetWidth, 'targetWidth', 350)
            .having((s) => s.targetHeight, 'targetHeight', 450)
            .having((s) => s.lockAspect, 'lockAspect', false),
      ],
    );

    blocTest<ImageResizeBloc, ImageResizeState>(
      'ImageResizePresetChanged updates to Square correctly',
      build: () => ImageResizeBloc(),
      act: (bloc) => bloc.add(const ImageResizePresetChanged(ResizePreset.square)),
      expect: () => [
        isA<ImageResizeState>()
            .having((s) => s.preset, 'preset', ResizePreset.square)
            .having((s) => s.targetWidth, 'targetWidth', 1080)
            .having((s) => s.targetHeight, 'targetHeight', 1080)
            .having((s) => s.lockAspect, 'lockAspect', true),
      ],
    );

    blocTest<ImageResizeBloc, ImageResizeState>(
      'ImageResizePresetChanged updates to Circle correctly',
      build: () => ImageResizeBloc(),
      act: (bloc) => bloc.add(const ImageResizePresetChanged(ResizePreset.circle)),
      expect: () => [
        isA<ImageResizeState>()
            .having((s) => s.preset, 'preset', ResizePreset.circle)
            .having((s) => s.targetWidth, 'targetWidth', 1080)
            .having((s) => s.targetHeight, 'targetHeight', 1080)
            .having((s) => s.lockAspect, 'lockAspect', true),
      ],
    );

    blocTest<ImageResizeBloc, ImageResizeState>(
      'ImageResizeLockAspectToggled toggles lockAspect',
      build: () => ImageResizeBloc(),
      act: (bloc) => bloc.add(const ImageResizeLockAspectToggled()),
      expect: () => [
        isA<ImageResizeState>().having((s) => s.lockAspect, 'lockAspect', false),
      ],
    );

    blocTest<ImageResizeBloc, ImageResizeState>(
      'ImageResizeWidthChanged updates height in 1:1 ratio for Square preset',
      build: () => ImageResizeBloc(),
      seed: () => const ImageResizeState(
        preset: ResizePreset.square,
        targetWidth: 1080,
        targetHeight: 1080,
        lockAspect: true,
      ),
      act: (bloc) => bloc.add(const ImageResizeWidthChanged(500)),
      expect: () => [
        isA<ImageResizeState>()
            .having((s) => s.targetWidth, 'targetWidth', 500)
            .having((s) => s.targetHeight, 'targetHeight', 500),
      ],
    );

    blocTest<ImageResizeBloc, ImageResizeState>(
      'ImageResizeHeightChanged updates width in 1:1 ratio for Circle preset',
      build: () => ImageResizeBloc(),
      seed: () => const ImageResizeState(
        preset: ResizePreset.circle,
        targetWidth: 1080,
        targetHeight: 1080,
        lockAspect: true,
      ),
      act: (bloc) => bloc.add(const ImageResizeHeightChanged(720)),
      expect: () => [
        isA<ImageResizeState>()
            .having((s) => s.targetWidth, 'targetWidth', 720)
            .having((s) => s.targetHeight, 'targetHeight', 720),
      ],
    );

    blocTest<ImageResizeBloc, ImageResizeState>(
      'ImageResizeReset resets state to initial defaults',
      build: () => ImageResizeBloc(),
      seed: () => const ImageResizeState(
        preset: ResizePreset.circle,
        targetWidth: 1080,
        targetHeight: 1080,
        lockAspect: true,
      ),
      act: (bloc) => bloc.add(const ImageResizeReset()),
      expect: () => [
        const ImageResizeState(),
      ],
    );
  });
}
