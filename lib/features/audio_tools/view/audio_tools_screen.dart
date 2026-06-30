import 'package:flutter/material.dart';
import 'package:ptk_app/features/audio_tools/view/audio_convert_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_extract_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_merge_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_reverse_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_speed_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_trim_screen.dart';
import 'package:ptk_app/features/audio_tools/view/audio_volume_screen.dart';
import 'package:ptk_app/features/audio_tools/view/voice_recorder_screen.dart';

class AudioToolsScreen extends StatelessWidget {
  const AudioToolsScreen({super.key});

  static const _moduleColor = Color(0xFF059669);

  static const _tools = [
    (_AudioTool.trim, Icons.content_cut_rounded, 'Trim Audio', 'Cut audio to a specific time range', Color(0xFF2563EB)),
    (_AudioTool.merge, Icons.call_merge_rounded, 'Merge Audio', 'Join multiple audio clips into one', Color(0xFF7C3AED)),
    (_AudioTool.convert, Icons.swap_horiz_rounded, 'Convert Format', 'Convert between MP3, WAV, AAC, FLAC and more', Color(0xFF059669)),
    (_AudioTool.volume, Icons.volume_up_rounded, 'Change Volume', 'Increase or decrease audio loudness', Color(0xFFEA580C)),
    (_AudioTool.speed, Icons.speed_rounded, 'Change Speed', 'Play audio faster or slower (0.5x – 2.0x)', Color(0xFF0369A1)),
    (_AudioTool.reverse, Icons.undo_rounded, 'Reverse Audio', 'Play audio backwards', Color(0xFF6D28D9)),
    (_AudioTool.extract, Icons.audio_file_rounded, 'Extract from Video', 'Save audio track from a video file', Color(0xFFDC2626)),
    (_AudioTool.recorder, Icons.mic_rounded, 'Voice Recorder', 'Record audio directly from microphone', Color(0xFF0891B2)),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Audio Tools')),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _moduleColor.withValues(alpha: 0.12),
                    _moduleColor.withValues(alpha: 0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _moduleColor.withValues(alpha: 0.18)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: _moduleColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.audio_file_rounded, color: _moduleColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Audio Tools', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                        Text('8 tools · fully offline', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text('Tools', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.separated(
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemCount: _tools.length,
              itemBuilder: (context, i) {
                final t = _tools[i];
                return _FeatureTile(icon: t.$2, label: t.$3, description: t.$4, color: t.$5, onTap: () => _navigate(context, t.$1));
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, _AudioTool tool) {
    final Widget screen = switch (tool) {
      _AudioTool.trim => const AudioTrimScreen(),
      _AudioTool.merge => const AudioMergeScreen(),
      _AudioTool.convert => const AudioConvertScreen(),
      _AudioTool.volume => const AudioVolumeScreen(),
      _AudioTool.speed => const AudioSpeedScreen(),
      _AudioTool.reverse => const AudioReverseScreen(),
      _AudioTool.extract => const AudioExtractScreen(),
      _AudioTool.recorder => const VoiceRecorderScreen(),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

enum _AudioTool { trim, merge, convert, volume, speed, reverse, extract, recorder }

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.label, required this.description, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final String description;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: colorScheme.surfaceContainerLow,
            border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13)),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                      const SizedBox(height: 2),
                      Text(description, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant, height: 1.3)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, size: 13, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
