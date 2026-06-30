import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/audio_tools/bloc/voice_recorder_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VoiceRecorderScreen extends StatelessWidget {
  const VoiceRecorderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoiceRecorderBloc(),
      child: const _VoiceRecorderView(),
    );
  }
}

class _VoiceRecorderView extends StatelessWidget {
  const _VoiceRecorderView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VoiceRecorderBloc, VoiceRecorderState>(
      listener: (context, state) {
        if (state.status == VoiceRecorderStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Voice Recording from PrivacyToolKit',
            onDone: () => context.read<VoiceRecorderBloc>().add(const VoiceRecorderReset()),
          );
        } else if (state.status == VoiceRecorderStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Recording failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Voice Recorder')),
        body: BlocBuilder<VoiceRecorderBloc, VoiceRecorderState>(
          builder: (context, state) {
            final isRecording = state.status == VoiceRecorderStatus.recording;
            final colorScheme = Theme.of(context).colorScheme;

            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Timer display
                  Text(
                    state.formattedDuration,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                          fontWeight: FontWeight.w300,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isRecording ? 'Recording…' : 'Tap to start recording',
                    style: TextStyle(
                      color: isRecording ? colorScheme.error : colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Record / Stop button
                  GestureDetector(
                    onTap: () {
                      if (isRecording) {
                        context.read<VoiceRecorderBloc>().add(const VoiceRecorderStopRecording());
                      } else {
                        context.read<VoiceRecorderBloc>().add(const VoiceRecorderStartRecording());
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isRecording ? colorScheme.error : colorScheme.primary,
                        boxShadow: [
                          BoxShadow(
                            color: (isRecording ? colorScheme.error : colorScheme.primary)
                                .withValues(alpha: 0.3),
                            blurRadius: 24,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                  if (isRecording)
                    TextButton(
                      onPressed: () =>
                          context.read<VoiceRecorderBloc>().add(const VoiceRecorderReset()),
                      child: const Text('Cancel'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
