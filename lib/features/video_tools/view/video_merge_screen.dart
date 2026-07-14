import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/video_tools/bloc/video_merge_bloc.dart';
import 'package:ptk_app/shared/widgets/result_sheet.dart';

class VideoMergeScreen extends StatelessWidget {
  const VideoMergeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VideoMergeBloc(),
      child: const _VideoMergeView(),
    );
  }
}

class _VideoMergeView extends StatelessWidget {
  const _VideoMergeView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<VideoMergeBloc, VideoMergeState>(
      listener: (context, state) {
        if (state.status == VideoMergeStatus.success && state.outputFile != null) {
          ResultSheet.show(
            context,
            outputFiles: [state.outputFile!],
            subject: 'Merged Video from PrivacyToolKit',
            onDone: () =>
                context.read<VideoMergeBloc>().add(const VideoMergeReset()),
          );
        } else if (state.status == VideoMergeStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Merge failed'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Merge Videos'),
          actions: [
            BlocBuilder<VideoMergeBloc, VideoMergeState>(
              builder: (context, state) {
                if (state.inputFiles.isNotEmpty) {
                  return TextButton.icon(
                    onPressed: () => context
                        .read<VideoMergeBloc>()
                        .add(const VideoMergeFilesAdded()),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: BlocBuilder<VideoMergeBloc, VideoMergeState>(
          builder: (context, state) {
            if (state.status == VideoMergeStatus.processing) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Merging videos…'),
                  ],
                ),
              );
            }

            if (state.status == VideoMergeStatus.loading) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading videos and metadata…'),
                  ],
                ),
              );
            }

            if (state.inputFiles.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.video_library_rounded,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No videos selected',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select two or more videos to merge them together.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => context
                          .read<VideoMergeBloc>()
                          .add(const VideoMergeFilesAdded()),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Select Videos'),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.25),
                          Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.08),
                        ],
                      ),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2),
                        width: 1.2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              size: 18, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Drag items to reorder the merging sequence. Tap the trim icon to select duration.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _TransitionSettingsCard(state: state),
                const SizedBox(height: 12),
                Expanded(
                  child: ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: state.inputFiles.length,
                    onReorder: (oldIdx, newIdx) {
                      context.read<VideoMergeBloc>().add(VideoMergeReorder(oldIdx, newIdx));
                    },
                    itemBuilder: (context, index) {
                      final segment = state.inputFiles[index];
                      final filename = segment.file.path.split('/').last;

                      final hasDuration = segment.duration != null;
                      final isTrimmed = segment.startTime > Duration.zero || segment.endTime != null;

                      String durationText = 'Duration: Unknown';
                      if (hasDuration) {
                        durationText = 'Length: ${_formatDuration(segment.duration!)}';
                      }

                      String trimText = 'Full Video';
                      if (isTrimmed) {
                        final endFormatted = segment.endTime != null
                            ? _formatDuration(segment.endTime!)
                            : (hasDuration ? _formatDuration(segment.duration!) : 'End');
                        trimText = 'Trimmed: ${_formatDuration(segment.startTime)} - $endFormatted';
                      }

                      return Padding(
                        key: ValueKey(segment.file.path),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
                                Theme.of(context).colorScheme.surface.withValues(alpha: 0.35),
                              ],
                            ),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.28),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.drag_handle_rounded,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.video_file_rounded,
                                    color: Theme.of(context).colorScheme.primary,
                                    size: 24,
                                  ),
                                ),
                              ],
                            ),
                            title: Text(
                              filename,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    durationText,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      color: isTrimmed
                                          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                                          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
                                      border: Border.all(
                                        color: isTrimmed
                                            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.24)
                                            : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      trimText,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: isTrimmed
                                            ? Theme.of(context).colorScheme.primary
                                            : Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.cut_rounded),
                                  tooltip: 'Trim duration',
                                  onPressed: () {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                      ),
                                      builder: (sheetCtx) => _TrimBottomSheet(
                                        segment: segment,
                                        onSave: (start, end) {
                                          context.read<VideoMergeBloc>().add(
                                                VideoMergeDurationChanged(
                                                  index: index,
                                                  startTime: start,
                                                  endTime: end,
                                                ),
                                              );
                                        },
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded),
                                  color: Theme.of(context).colorScheme.error,
                                  tooltip: 'Remove video',
                                  onPressed: () {
                                    context.read<VideoMergeBloc>().add(VideoMergeFileRemoved(index));
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: BlocBuilder<VideoMergeBloc, VideoMergeState>(
          builder: (context, state) {
            if (state.inputFiles.isEmpty || state.status == VideoMergeStatus.processing) {
              return const SizedBox.shrink();
            }

            return SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context
                            .read<VideoMergeBloc>()
                            .add(const VideoMergeFilesAdded()),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add More'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: state.canMerge && state.isTransitionDurationValid
                            ? () => context
                                .read<VideoMergeBloc>()
                                .add(const VideoMergeExecute())
                            : null,
                        icon: const Icon(Icons.call_merge_rounded),
                        label: const Text('Merge Videos'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

String _formatDuration(Duration d) {
  final hours = d.inHours;
  final mins = d.inMinutes % 60;
  final secs = d.inSeconds % 60;
  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

class _TrimBottomSheet extends StatefulWidget {
  const _TrimBottomSheet({
    required this.segment,
    required this.onSave,
  });

  final VideoSegment segment;
  final void Function(Duration start, Duration? end) onSave;

  @override
  State<_TrimBottomSheet> createState() => _TrimBottomSheetState();
}

class _TrimBottomSheetState extends State<_TrimBottomSheet> {
  late double _startMs;
  late double _endMs;
  late double _maxMs;

  @override
  void initState() {
    super.initState();
    _startMs = widget.segment.startTime.inMilliseconds.toDouble();
    _maxMs = (widget.segment.duration ?? const Duration(minutes: 10)).inMilliseconds.toDouble();
    _endMs = (widget.segment.endTime ?? widget.segment.duration ?? const Duration(minutes: 10))
        .inMilliseconds
        .toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasDuration = widget.segment.duration != null;
    final totalDuration = widget.segment.duration;

    final startDur = Duration(milliseconds: _startMs.toInt());
    final endDur = Duration(milliseconds: _endMs.toInt());
    final selectedDur = endDur - startDur;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Trim Video',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.segment.file.path.split('/').last,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 24),
          if (hasDuration) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Start Time', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
                    Text(_formatDuration(startDur), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('End Time', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
                    Text(_formatDuration(endDur), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            RangeSlider(
              values: RangeValues(_startMs, _endMs),
              min: 0.0,
              max: _maxMs,
              activeColor: colorScheme.primary,
              inactiveColor: colorScheme.primary.withValues(alpha: 0.2),
              onChanged: (values) {
                if (values.end - values.start >= 100) { // minimum 100ms
                  setState(() {
                    _startMs = values.start;
                    _endMs = values.end;
                  });
                }
              },
            ),
            Center(
              child: Text(
                'Trimmed Duration: ${_formatDuration(selectedDur)} / ${_formatDuration(totalDuration!)}',
                style: TextStyle(fontSize: 12, color: colorScheme.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ] else ...[
            const Text(
              'Video duration could not be fetched automatically. Please enter trim times manually.',
              style: TextStyle(fontSize: 12, color: Colors.orange),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: (_startMs / 1000.0).toStringAsFixed(1),
                    decoration: const InputDecoration(
                      labelText: 'Start Time (seconds)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (val) {
                      final parsed = double.tryParse(val);
                      if (parsed != null && parsed >= 0) {
                        setState(() {
                          _startMs = parsed * 1000.0;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    initialValue: (_endMs / 1000.0).toStringAsFixed(1),
                    decoration: const InputDecoration(
                      labelText: 'End Time (seconds)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (val) {
                      final parsed = double.tryParse(val);
                      if (parsed != null && parsed > 0) {
                        setState(() {
                          _endMs = parsed * 1000.0;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _startMs = 0.0;
                      _endMs = _maxMs;
                    });
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final start = Duration(milliseconds: _startMs.toInt());
                    final end = hasDuration && _endMs == _maxMs
                        ? null
                        : Duration(milliseconds: _endMs.toInt());
                    widget.onSave(start, end);
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TransitionSettingsCard extends StatelessWidget {
  const _TransitionSettingsCard({required this.state});

  final VideoMergeState state;

  @override
  Widget build(BuildContext context) {
    final maxSecs = state.shortestSegmentDuration;
    final bool canHaveTransitions = maxSecs >= 0.5;
    final double sliderMax = maxSecs < 0.5 ? 0.5 : (maxSecs > 2.0 ? 2.0 : maxSecs);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
              Theme.of(context).colorScheme.surface.withValues(alpha: 0.35),
            ],
          ),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.28),
            width: 1.5,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.movie_filter_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Transition Settings',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: state.transitionType,
              decoration: const InputDecoration(
                labelText: 'Transition Style',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'none', child: Text('None (Fast Copy)')),
                DropdownMenuItem(value: 'fade', child: Text('Crossfade')),
                DropdownMenuItem(value: 'wipeleft', child: Text('Wipe Left')),
                DropdownMenuItem(value: 'wiperight', child: Text('Wipe Right')),
                DropdownMenuItem(value: 'slideleft', child: Text('Slide Left')),
                DropdownMenuItem(value: 'slideright', child: Text('Slide Right')),
                DropdownMenuItem(value: 'circleopen', child: Text('Circle Open')),
                DropdownMenuItem(value: 'dissolve', child: Text('Dissolve')),
              ],
              onChanged: (val) {
                if (val != null) {
                  context
                      .read<VideoMergeBloc>()
                      .add(VideoMergeTransitionTypeChanged(val));
                }
              },
            ),
            if (state.transitionType != 'none') ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Duration: ${state.transitionDuration.toStringAsFixed(1)}s',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  if (!canHaveTransitions)
                    Text(
                      'Min 0.5s video required',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  else
                    Text(
                      'Max available: ${maxSecs.toStringAsFixed(1)}s',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              Slider(
                value: state.transitionDuration.clamp(0.5, sliderMax),
                min: 0.5,
                max: sliderMax,
                divisions: sliderMax > 0.5 ? ((sliderMax - 0.5) / 0.1).round() : 1,
                label: '${state.transitionDuration.toStringAsFixed(1)}s',
                onChanged: canHaveTransitions
                    ? (val) {
                        context
                            .read<VideoMergeBloc>()
                            .add(VideoMergeTransitionDurationChanged(val));
                      }
                    : null,
              ),
              if (!canHaveTransitions) ...[
                const SizedBox(height: 8),
                Text(
                  'Warning: Some of your video segments are too short (< 0.5s) to apply transitions. Please remove them or choose "None (Fast Copy)" to merge.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
