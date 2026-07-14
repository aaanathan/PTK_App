import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/audio_tools/bloc/audio_trim_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class AudioTrimScreen extends StatelessWidget {
  const AudioTrimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AudioTrimBloc(),
      child: const _AudioTrimView(),
    );
  }
}

class _AudioTrimView extends StatelessWidget {
  const _AudioTrimView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioTrimBloc, AudioTrimState>(
      listener: (context, state) {
        if (state.status == AudioTrimStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            originalFile: state.inputFile,
            subject: 'Audio from PrivacyToolKit',
            onDone: () => context.read<AudioTrimBloc>().add(const AudioTrimReset()),
          );
        } else if (state.status == AudioTrimStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Trim failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Trim Audio')),
        body: BlocBuilder<AudioTrimBloc, AudioTrimState>(
          builder: (context, state) {
            if (state.status == AudioTrimStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Trimming audio…'),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AudioPickerCard(state: state),
                  if (state.hasInput) ...[
                    const SizedBox(height: 20),
                    _TrimControls(state: state),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => context
                            .read<AudioTrimBloc>()
                            .add(const AudioTrimExecute()),
                        icon: const Icon(Icons.content_cut_rounded),
                        label: const Text('Trim'),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AudioPickerCard extends StatelessWidget {
  const _AudioPickerCard({required this.state});
  final AudioTrimState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = state.inputFile != null;

    return Card(
      child: InkWell(
        onTap: () => context.read<AudioTrimBloc>().add(const AudioTrimFilePicked()),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: hasFile
              ? Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.audio_file_rounded,
                        color: Color(0xFF059669),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.inputFile!.path.split('/').last,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (state.durationSeconds > 0)
                            Text(
                              'Duration: ${_formatDuration(state.durationSeconds)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<AudioTrimBloc>()
                          .add(const AudioTrimFilePicked()),
                      child: const Text('Change'),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Icon(Icons.audio_file_rounded,
                        size: 40, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text(
                      'Tap to pick an audio file',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MP3 · WAV · AAC · M4A · OGG · FLAC',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  String _formatDuration(double seconds) {
    final total = seconds.round();
    final m = total ~/ 60;
    final s = total % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _TrimControls extends StatelessWidget {
  const _TrimControls({required this.state});
  final AudioTrimState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trim Range (seconds)',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _SecondsField(
                label: 'Start (s)',
                value: state.startSeconds,
                onChanged: (v) => context
                    .read<AudioTrimBloc>()
                    .add(AudioTrimStartSecondsChanged(v)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _SecondsField(
                label: 'End (s)',
                value: state.endSeconds,
                onChanged: (v) => context
                    .read<AudioTrimBloc>()
                    .add(AudioTrimEndSecondsChanged(v)),
              ),
            ),
          ],
        ),
        if (state.durationSeconds > 0) ...[
          const SizedBox(height: 8),
          Text(
            'Clip length: ${(state.endSeconds - state.startSeconds).clamp(0, double.infinity).toStringAsFixed(1)}s',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _SecondsField extends StatefulWidget {
  const _SecondsField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_SecondsField> createState() => _SecondsFieldState();
}

class _SecondsFieldState extends State<_SecondsField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toStringAsFixed(1));
  }

  @override
  void didUpdateWidget(_SecondsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final formatted = widget.value.toStringAsFixed(1);
      if (_controller.text != formatted) {
        _controller.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: InputDecoration(
        labelText: widget.label,
        border: const OutlineInputBorder(),
        suffixText: 's',
      ),
      onChanged: (v) {
        final parsed = double.tryParse(v);
        if (parsed != null) widget.onChanged(parsed);
      },
    );
  }
}
