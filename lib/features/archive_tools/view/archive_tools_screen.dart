import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:ptk_app/shared/utils/app_tool_registry.dart';
import 'package:ptk_app/shared/widgets/feature_tile.dart';
import 'package:ptk_app/shared/widgets/liquid_glass_card.dart';
import 'package:ptk_app/features/archive_tools/view/archive_create_screen.dart';
import 'package:ptk_app/features/archive_tools/view/archive_extract_screen.dart';

class ArchiveToolsScreen extends StatelessWidget {
  const ArchiveToolsScreen({super.key});

  static const _moduleColor = Color(0xFF0891B2);

  static const _tools = [
    (
      _ArchiveTool.create,
      Icons.folder_zip_rounded,
      'Create ZIP',
      'Compress multiple files into a single .zip archive',
      Color(0xFF0891B2),
    ),
    (
      _ArchiveTool.extract,
      Icons.unarchive_rounded,
      'Extract Archive',
      'Decompress ZIP, TAR, GZ, BZ2 archives',
      Color(0xFF7C3AED),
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
        title: const Text('Archive Tools'),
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
                            child: const Icon(Icons.folder_zip_rounded, color: _moduleColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Archive Tools',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                Text(
                                  '2 tools · fully offline',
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
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Tools',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: BlocBuilder<FavoritesBloc, FavoritesState>(
                  builder: (context, favState) {
                    return SliverList.separated(
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemCount: _tools.length,
                      itemBuilder: (context, index) {
                        final t = _tools[index];
                        final toolId = switch (t.$1) {
                          _ArchiveTool.create => AppToolId.archiveCreate,
                          _ArchiveTool.extract => AppToolId.archiveExtract,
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

  void _navigate(BuildContext context, _ArchiveTool tool) {
    final screen = switch (tool) {
      _ArchiveTool.create => const ArchiveCreateScreen(),
      _ArchiveTool.extract => const ArchiveExtractScreen(),
    };
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

enum _ArchiveTool { create, extract }


