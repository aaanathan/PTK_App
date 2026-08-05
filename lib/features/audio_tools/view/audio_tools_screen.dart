import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:ptk_app/shared/utils/app_tool_registry.dart';
import 'package:ptk_app/shared/widgets/feature_tile.dart';
import 'package:ptk_app/shared/widgets/liquid_glass_card.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Audio Tools'),
      ),
      body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: LiquidGlassCard(
                    accentColor: _moduleColor,
                    borderRadius: 16.0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.white.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.12)
                                    : Colors.black.withValues(alpha: 0.06),
                                width: 0.8,
                              ),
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
                sliver: BlocBuilder<FavoritesBloc, FavoritesState>(
                  builder: (context, favState) {
                    return SliverList.separated(
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemCount: _tools.length,
                      itemBuilder: (context, i) {
                        final t = _tools[i];
                        final toolId = switch (t.$1) {
                          _AudioTool.trim => AppToolId.audioTrim,
                          _AudioTool.merge => AppToolId.audioMerge,
                          _AudioTool.convert => AppToolId.audioConvert,
                          _AudioTool.volume => AppToolId.audioVolume,
                          _AudioTool.speed => AppToolId.audioSpeed,
                          _AudioTool.reverse => AppToolId.audioReverse,
                          _AudioTool.extract => AppToolId.audioExtract,
                          _AudioTool.recorder => AppToolId.audioRecorder,
                        };
                        final isFav = favState.favoriteToolIds.contains(toolId.name);
                        return FeatureTile(
                          icon: t.$2,
                          label: t.$3,
                          description: t.$4,
                          color: t.$5,
                          isFavorite: isFav,
                          onFavoriteTap: () {
                            context.read<FavoritesBloc>().add(ToggleFavorite(toolId.name));
                          },
                          onTap: () => _navigate(context, t.$1),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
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


