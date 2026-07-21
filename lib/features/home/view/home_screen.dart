import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ptk_app/core/modules/app_module.dart';
import 'package:ptk_app/core/modules/module_registry.dart';
import 'package:ptk_app/shared/theme/theme_bloc.dart';
import 'package:ptk_app/shared/theme/theme_switcher_sheet.dart';
import 'package:ptk_app/shared/utils/app_router.dart';
import 'package:ptk_app/shared/widgets/liquid_glass_card.dart';
import 'package:ptk_app/features/home/bloc/favorites_bloc.dart';
import 'package:ptk_app/shared/utils/app_tool_registry.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      drawer: const _HomeDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            surfaceTintColor: Colors.transparent,
            iconTheme: IconThemeData(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0A0F1D) : Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                    width: 0.8,
                  ),
                ),
              ),
            ),
            // Collapsed state: logo + name + info button
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'PrivacyToolKit',
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            titleSpacing: 16,
            actions: [
              IconButton(
                icon: Icon(
                  Icons.info_outline_rounded,
                  color: isDark ? Colors.white70 : const Color(0xFF475569),
                ),
                tooltip: 'About',
                onPressed: () => AppRouter.goAppInfo(context),
              ),
              const SizedBox(width: 4),
            ],
          ),

          const SliverToBoxAdapter(
            child: _HeroSection(),
          ),

          const SliverToBoxAdapter(
            child: _FavoritesSection(),
          ),

          // ── Section subtitle ────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Choose a module to get started',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),

          // ── Module cards ────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final module = ModuleRegistry.all[index];
                  return _ModuleCard(
                    module: module,
                    onTap: module.isAvailable
                        ? () => AppRouter.goModule(context, module.id)
                        : null,
                  );
                },
                childCount: ModuleRegistry.all.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

// ── Module card (Kyant0 AndroidLiquidGlass Spec) ─────────────────────────────

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module, this.onTap});
  final AppModule module;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final available = module.isAvailable;
    final accent = available
        ? module.color
        : colorScheme.onSurface.withValues(alpha: 0.4);

    return LiquidGlassCard(
      accentColor: available ? accent : null,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: available
                        ? (Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.white.withValues(alpha: 0.35))
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: available
                          ? (Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withValues(alpha: 0.12)
                              : Colors.black.withValues(alpha: 0.06))
                          : Colors.transparent,
                      width: 0.8,
                    ),
                  ),
                  child: Icon(
                    module.icon,
                    size: 24,
                    color: available ? accent : colorScheme.onSurfaceVariant,
                  ),
                ),
                if (!available)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Soon',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else if (module.toolCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${module.toolCount} tools',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              module.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: available
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : const Color(0xFF0F172A))
                    : colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              module.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white70
                    : const Color(0xFF475569),
                fontSize: 11.5,
                height: 1.3,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Side Menu Drawer ──────────────────────────────────────────────────────────

class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    const modules = ModuleRegistry.all;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        margin: EdgeInsets.fromLTRB(
          12,
          MediaQuery.of(context).padding.top + 12,
          0,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0x33000000) : const Color(0x0A0F172A),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            color: isDark ? const Color(0xFF0F172A) : Colors.white,
            child: Column(
              children: [
                // Header styled like a premium panel
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    border: Border(
                      bottom: BorderSide(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
                        width: 0.8,
                      ),
                    ),
                  ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/icon/app_icon.png',
                            width: 38,
                            height: 38,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'PrivacyToolKit',
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Title/Category Label
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'MODULES',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  // List of the three modules
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: modules.length,
                      itemBuilder: (context, index) {
                        final module = modules[index];
                        final available = module.isAvailable;
                        final accent = available
                            ? module.color
                            : colorScheme.onSurface.withValues(alpha: 0.4);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: available
                                  ? () {
                                      // Close drawer first
                                      Navigator.of(context).pop();
                                      // Navigate to module
                                      AppRouter.goModule(context, module.id);
                                    }
                                  : null,
                              borderRadius: BorderRadius.circular(14),
                              child: Ink(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  color: available
                                      ? accent.withValues(alpha: isDark ? 0.08 : 0.05)
                                      : colorScheme.surfaceContainerLow,
                                  border: Border.all(
                                    color: available
                                        ? accent.withValues(alpha: isDark ? 0.25 : 0.15)
                                        : colorScheme.outlineVariant,
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: available
                                          ? accent.withValues(alpha: 0.03)
                                          : Colors.transparent,
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: available
                                              ? accent.withValues(alpha: 0.14)
                                              : colorScheme.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Icon(
                                          module.icon,
                                          color: available ? accent : colorScheme.onSurfaceVariant,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          module.name,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: -0.2,
                                            color: available
                                                ? colorScheme.onSurface
                                                : colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                                          ),
                                        ),
                                      ),
                                      if (!available)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme.surfaceContainerHighest,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            'Soon',
                                            style: theme.textTheme.labelSmall?.copyWith(
                                              color: colorScheme.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        )
                                      else
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Footer
                  const Divider(height: 1),
                  BlocBuilder<ThemeBloc, ThemeState>(
                    builder: (context, state) {
                      final IconData themeIcon;
                      final String themeName;
                      switch (state.themeMode) {
                        case ThemeMode.light:
                          themeIcon = Icons.light_mode_rounded;
                          themeName = 'Light';
                        case ThemeMode.dark:
                          themeIcon = Icons.dark_mode_rounded;
                          themeName = 'Dark';
                        case ThemeMode.system:
                          themeIcon = Icons.brightness_auto_rounded;
                          themeName = 'System';
                      }

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        leading: Icon(
                          themeIcon,
                          color: colorScheme.primary,
                        ),
                        title: Text(
                          'Theme',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              themeName,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).pop();
                          ThemeSwitcherSheet.show(context);
                        },
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    leading: Icon(
                      Icons.info_outline_rounded,
                      color: colorScheme.primary,
                    ),
                    title: Text(
                      'About & Zero-Trace Policy',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                    onTap: () {
                      Navigator.of(context).pop();
                      AppRouter.goAppInfo(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }

// ── Hero Section with Dynamic Greetings & Overlapping Theme-Aware Cards ──────

class _HeroSection extends StatefulWidget {
  const _HeroSection();

  @override
  State<_HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<_HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Determine Greeting & Icon based on time of day
    final hour = DateTime.now().hour;
    final String greeting;
    final IconData greetingIcon;
    if (hour < 12) {
      greeting = 'Good morning';
      greetingIcon = Icons.wb_sunny_rounded;
    } else if (hour < 17) {
      greeting = 'Good afternoon';
      greetingIcon = Icons.sunny;
    } else if (hour < 21) {
      greeting = 'Good evening';
      greetingIcon = Icons.wb_twilight_rounded;
    } else {
      greeting = 'Good night';
      greetingIcon = Icons.nights_stay_rounded;
    }

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final String themeModeName;
        final IconData themeModeIcon;
        switch (themeState.themeMode) {
          case ThemeMode.light:
            themeModeName = 'Light Mode';
            themeModeIcon = Icons.light_mode_rounded;
          case ThemeMode.dark:
            themeModeName = 'Dark Mode';
            themeModeIcon = Icons.dark_mode_rounded;
          case ThemeMode.system:
            themeModeName = 'System Theme';
            themeModeIcon = Icons.brightness_auto_rounded;
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // 1. Animated moving gradient banner with bottom fade mask
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final double progress = _controller.value;
                final double angle = progress * 2 * math.pi;

                final Alignment beginAlignment = Alignment(
                  math.cos(angle),
                  math.sin(angle),
                );
                final Alignment endAlignment = Alignment(
                  math.cos(angle + math.pi),
                  math.sin(angle + math.pi),
                );

                return ShaderMask(
                  shaderCallback: (rect) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black,
                        Colors.black,
                        Colors.black54,
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.45, 0.75, 1.0],
                    ).createShader(rect);
                  },
                  blendMode: BlendMode.dstIn,
                  child: Container(
                    width: double.infinity,
                    height: 210,
                    margin: const EdgeInsets.only(bottom: 70),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: beginAlignment,
                        end: endAlignment,
                        colors: isDark
                            ? [
                                colorScheme.primary.withValues(alpha: 0.35),
                                colorScheme.secondary.withValues(alpha: 0.20),
                                colorScheme.tertiary.withValues(alpha: 0.15),
                                Colors.transparent,
                              ]
                            : [
                                colorScheme.primary.withValues(alpha: 0.22),
                                colorScheme.secondary.withValues(alpha: 0.14),
                                colorScheme.tertiary.withValues(alpha: 0.08),
                                Colors.transparent,
                              ],
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(36),
                        bottomRight: Radius.circular(36),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 60),
                    child: child,
                  ),
                );
              },
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(
                              greetingIcon,
                              color: isDark ? Colors.amber[300] : Colors.amber[700],
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              greeting,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: isDark ? Colors.white70 : const Color(0xFF475569),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Privacy Advocate',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'All tools process entirely on-device.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark ? Colors.white54 : const Color(0xFF64748B),
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Decorative custom-designed premium shield/privacy badge
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.03),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.12)
                            : Colors.black.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.verified_user_rounded,
                        color: colorScheme.primary,
                        size: 38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 2. Overlapping cards row
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _OverlappingCard(
                      icon: Icons.offline_bolt_rounded,
                      title: '100% Offline',
                      subtitle: 'Secure Engine',
                      color: const Color(0xFF10B981),
                      onTap: () => _showExplanationDialog(
                        context,
                        '100% Offline Engine',
                        'PrivacyToolKit is built on a strict "Zero-Network" architecture. Every feature—including PDF parsing, image resizing, and cryptographic signing—runs purely in local memory using compiled Dart and C++ binaries. No APIs, telemetry, or server roundtrips.',
                      ),
                    ),
                    const SizedBox(width: 12),
                    _OverlappingCard(
                      icon: Icons.security_rounded,
                      title: 'Zero Trace',
                      subtitle: 'No File Storage',
                      color: const Color(0xFF3B82F6),
                      onTap: () => _showExplanationDialog(
                        context,
                        'Zero-Trace Guarantee',
                        'Any files you process are held temporarily in the application sandbox memory. As soon as you complete your task, close a tool, or exit the app, all cached segments are permanently overwritten and garbage collected.',
                      ),
                    ),
                    const SizedBox(width: 12),
                    _OverlappingCard(
                      icon: themeModeIcon,
                      title: themeModeName,
                      subtitle: 'App Theme',
                      color: const Color(0xFF8B5CF6),
                      onTap: () => ThemeSwitcherSheet.show(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showExplanationDialog(BuildContext context, String title, String body) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark
              ? const Color(0xFF131C31)
              : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          content: Text(
            body,
            style: TextStyle(
              color: isDark ? Colors.white70 : const Color(0xFF475569),
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Dismiss',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OverlappingCard extends StatelessWidget {
  const _OverlappingCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 150,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: LiquidGlassCard(
        borderRadius: 20,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.15 : 0.10),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: color.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: color,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isDark ? Colors.white54 : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoritesSection extends StatelessWidget {
  const _FavoritesSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, state) {
        final favoriteTools = state.favoriteToolIds
            .map((idStr) => AppToolRegistry.getToolByIdString(idStr))
            .whereType<AppTool>()
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Favourite Tools',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (favoriteTools.isNotEmpty)
                    Text(
                      '${favoriteTools.length} saved',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 110,
              child: favoriteTools.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: LiquidGlassCard(
                        accentColor: theme.colorScheme.primary,
                        borderRadius: 16.0,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.star_outline_rounded,
                                color: isDark ? Colors.white38 : const Color(0xFF94A3B8),
                                size: 24,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'No favorites yet',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tap the star icon next to any tool to add it here.',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: isDark ? Colors.white54 : const Color(0xFF64748B),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: favoriteTools.length,
                      itemBuilder: (context, index) {
                        return _FavoriteToolCard(tool: favoriteTools[index]);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FavoriteToolCard extends StatelessWidget {
  const _FavoriteToolCard({required this.tool});
  final AppTool tool;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      child: LiquidGlassCard(
        accentColor: tool.color,
        onTap: () => tool.launch(context),
        borderRadius: 16.0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tool.color.withValues(alpha: isDark ? 0.08 : 0.05),
                  Colors.transparent,
                ],
              ),
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: tool.color.withValues(alpha: isDark ? 0.12 : 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: tool.color.withValues(alpha: isDark ? 0.25 : 0.15),
                          width: 1.0,
                        ),
                      ),
                      child: Icon(
                        tool.icon,
                        color: tool.color,
                        size: 20,
                      ),
                    ),
                    Icon(
                      Icons.star_rounded,
                      color: Colors.amber[600],
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        tool.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          letterSpacing: -0.3,
                          height: 1.25,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tool.category.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          color: tool.color,
                          letterSpacing: 0.6,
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
    );
  }
}
