import 'package:flutter/material.dart';

class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final Color? accentColor;
  final VoidCallback? onTap;

  const LiquidGlassCard({
    required this.child,
    super.key,
    this.borderRadius = 24.0,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor = isDark
        ? const Color(0xFF131C31)
        : Colors.white;

    final borderColor = accentColor != null
        ? accentColor!.withValues(alpha: isDark ? 0.35 : 0.25)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0));

    final shadowColor = accentColor != null
        ? accentColor!.withValues(alpha: isDark ? 0.15 : 0.08)
        : (isDark ? const Color(0x33000000) : const Color(0x060F172A));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor,
              width: 1.0,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              splashColor: isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : Colors.black.withValues(alpha: 0.03),
              highlightColor: isDark
                  ? Colors.white.withValues(alpha: 0.01)
                  : Colors.black.withValues(alpha: 0.01),
              hoverColor: Colors.transparent,
              overlayColor: WidgetStateProperty.all(Colors.transparent),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
