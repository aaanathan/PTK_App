import 'package:flutter/material.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Video Tools')),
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
                return _FeatureTile(
                  icon: t.$2, label: t.$3, description: t.$4, color: t.$5,
                  onTap: () => _navigate(context, t.$1),
                );
              },
            ),
          ),
        ],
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
