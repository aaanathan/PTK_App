import 'package:flutter/material.dart';
import 'package:ptk_app/shared/utils/app_router.dart';

class ImageToolsScreen extends StatelessWidget {
  const ImageToolsScreen({super.key});

  static const _tools = [
    (
      _ImageTool.convert,
      Icons.swap_horiz_rounded,
      'Convert Format',
      'Change between JPEG, PNG, WebP and BMP',
      Color(0xFF7C3AED),
    ),
    (
      _ImageTool.resize,
      Icons.photo_size_select_large_rounded,
      'Resize Image',
      'Change dimensions with aspect ratio lock',
      Color(0xFF2563EB),
    ),
    (
      _ImageTool.compress,
      Icons.compress_rounded,
      'Compress',
      'Reduce file size by adjusting JPEG quality',
      Color(0xFF059669),
    ),
    (
      _ImageTool.crop,
      Icons.crop_rounded,
      'Crop Image',
      'Cut and frame images with grid guidelines',
      Color(0xFFEA580C),
    ),
    (
      _ImageTool.rotate,
      Icons.rotate_right_rounded,
      'Rotate Image',
      'Rotate by 90, 180 or 270 degrees',
      Color(0xFF0891B2),
    ),
    (
      _ImageTool.flip,
      Icons.flip_rounded,
      'Flip Image',
      'Mirror horizontally or vertically',
      Color(0xFF0369A1),
    ),
    (
      _ImageTool.filter,
      Icons.auto_fix_high_rounded,
      'Filters & Effects',
      'Grayscale, sepia, brightness and contrast',
      Color(0xFF6D28D9),
    ),
    (
      _ImageTool.watermark,
      Icons.branding_watermark_rounded,
      'Add Watermark',
      'Overlay custom text watermark on images',
      Color(0xFFB45309),
    ),
    (
      _ImageTool.eraser,
      Icons.blur_on_rounded,
      'Remove Background',
      'Erase solid or green screen backgrounds',
      Color(0xFFDB2777),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Image Conversion')),
      body: CustomScrollView(
        slivers: [
          // Module header strip
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF7C3AED).withValues(alpha: 0.12),
                    const Color(0xFF2563EB).withValues(alpha: 0.06),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C3AED).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.image_rounded,
                      color: Color(0xFF7C3AED),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Image Conversion',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          '9 tools · fully offline',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Section label
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Tools',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          // Feature tiles
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList.separated(
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemCount: _tools.length,
              itemBuilder: (context, index) {
                final t = _tools[index];
                return _FeatureTile(
                  icon: t.$2,
                  label: t.$3,
                  description: t.$4,
                  color: t.$5,
                  onTap: () => _navigateTo(context, t.$1),
                );
              },
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 32),
          ),
        ],
      ),
    );
  }

  void _navigateTo(BuildContext context, _ImageTool tool) {
    switch (tool) {
      case _ImageTool.convert:
        AppRouter.goImageConvert(context);
      case _ImageTool.resize:
        AppRouter.goImageResize(context);
      case _ImageTool.compress:
        AppRouter.goImageCompress(context);
      case _ImageTool.crop:
        AppRouter.goImageCrop(context);
      case _ImageTool.rotate:
        AppRouter.goImageRotate(context);
      case _ImageTool.flip:
        AppRouter.goImageFlip(context);
      case _ImageTool.filter:
        AppRouter.goImageFilter(context);
      case _ImageTool.watermark:
        AppRouter.goImageWatermark(context);
      case _ImageTool.eraser:
        AppRouter.goImageEraser(context);
    }
  }
}

enum _ImageTool { convert, resize, compress, crop, rotate, flip, filter, watermark, eraser }

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.label,
    required this.description,
    required this.color,
    required this.onTap,
  });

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
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
