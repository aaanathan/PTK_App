import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:ptk_app/shared/utils/app_tool_registry.dart';
import 'package:ptk_app/shared/widgets/feature_tile.dart';
import 'package:ptk_app/shared/widgets/liquid_glass_card.dart';
import 'package:ptk_app/features/video_tools/view/video_compress_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_convert_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_crop_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_merge_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_resize_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_rotate_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_speed_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_text_overlay_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_trim_screen.dart';
import 'package:ptk_app/features/video_tools/view/video_volume_screen.dart';

class VideoToolsScreen extends StatelessWidget {
  const VideoToolsScreen({super.key});

  static const _moduleColor = Color(0xFFE11D48);

  static const _tools = [
    (_VideoTool.trim, Icons.content_cut_rounded, 'Trim Video', 'Cut video to a specific time range', Color(0xFF2563EB)),
    (_VideoTool.merge, Icons.call_merge_rounded, 'Merge Videos', 'Concatenate multiple video clips into one', Color(0xFF7C3AED)),
    (_VideoTool.rotate, Icons.rotate_90_degrees_ccw_rounded, 'Rotate Video', 'Rotate video 90°, 180°, or 270°', Color(0xFF059669)),
    (_VideoTool.crop, Icons.crop_rounded, 'Crop Video', 'Remove borders or trim frame edges', Color(0xFFEA580C)),
    (_VideoTool.resize, Icons.photo_size_select_large_rounded, 'Resize Video', 'Change video resolution', Color(0xFF0369A1)),
    (_VideoTool.compress, Icons.compress_rounded, 'Compress Video', 'Reduce file size using H.264 encoding', Color(0xFF6D28D9)),
    (_VideoTool.convert, Icons.swap_horiz_rounded, 'Convert Format', 'Convert between MP4, MKV, AVI, MOV and more', Color(0xFF0891B2)),
    (_VideoTool.speed, Icons.speed_rounded, 'Change Speed', 'Play video faster or slower (0.5x – 2.0x)', Color(0xFF15803D)),
    (_VideoTool.volume, Icons.volume_up_rounded, 'Adjust Volume', 'Increase, decrease, or mute audio track', Color(0xFFB45309)),
    (_VideoTool.textOverlay, Icons.text_fields_rounded, 'Add Text Overlay', 'Burn text onto the video frames', Color(0xFFDC2626)),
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
        title: const Text('Video Tools'),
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
                            child: const Icon(Icons.video_file_rounded, color: _moduleColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Video Tools', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2)),
                                Text('10 tools · fully offline', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant)),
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
                          _VideoTool.trim => AppToolId.videoTrim,
                          _VideoTool.merge => AppToolId.videoMerge,
                          _VideoTool.rotate => AppToolId.videoRotate,
                          _VideoTool.crop => AppToolId.videoCrop,
                          _VideoTool.resize => AppToolId.videoResize,
                          _VideoTool.compress => AppToolId.videoCompress,
                          _VideoTool.convert => AppToolId.videoConvert,
                          _VideoTool.speed => AppToolId.videoSpeed,
                          _VideoTool.volume => AppToolId.videoVolume,
                          _VideoTool.textOverlay => AppToolId.videoTextOverlay,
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

  void _navigate(BuildContext context, _VideoTool tool) {
    final Widget screen = switch (tool) {
      _VideoTool.trim => const VideoTrimScreen(),
      _VideoTool.merge => const VideoMergeScreen(),
      _VideoTool.rotate => const VideoRotateScreen(),
      _VideoTool.crop => const VideoCropScreen(),
      _VideoTool.resize => const VideoResizeScreen(),
      _VideoTool.compress => const VideoCompressScreen(),
      _VideoTool.convert => const VideoConvertScreen(),
      _VideoTool.speed => const VideoSpeedScreen(),
      _VideoTool.volume => const VideoVolumeScreen(),
      _VideoTool.textOverlay => const VideoTextOverlayScreen(),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

enum _VideoTool { trim, merge, rotate, crop, resize, compress, convert, speed, volume, textOverlay }


