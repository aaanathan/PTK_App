import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:ptk_app/shared/utils/app_tool_registry.dart';
import 'package:ptk_app/shared/utils/app_router.dart';
import 'package:ptk_app/shared/widgets/feature_tile.dart';
import 'package:ptk_app/shared/widgets/liquid_glass_card.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Image Conversion'),
      ),
      body: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Module header strip
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: LiquidGlassCard(
                    accentColor: const Color(0xFF7C3AED),
                    borderRadius: 16.0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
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
                sliver: BlocBuilder<FavoritesBloc, FavoritesState>(
                  builder: (context, favState) {
                    return SliverList.separated(
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemCount: _tools.length,
                      itemBuilder: (context, index) {
                        final t = _tools[index];
                        final toolId = switch (t.$1) {
                          _ImageTool.convert => AppToolId.imageConvert,
                          _ImageTool.resize => AppToolId.imageResize,
                          _ImageTool.compress => AppToolId.imageCompress,
                          _ImageTool.crop => AppToolId.imageCrop,
                          _ImageTool.rotate => AppToolId.imageRotate,
                          _ImageTool.flip => AppToolId.imageFlip,
                          _ImageTool.filter => AppToolId.imageFilter,
                          _ImageTool.watermark => AppToolId.imageWatermark,
                          _ImageTool.eraser => AppToolId.imageEraser,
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
                          onTap: () => _navigateTo(context, t.$1),
                        );
                      },
                    );
                  },
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 32),
              ),
            ],
          ),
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


