import 'package:flutter/material.dart';

class ProgressSheet extends StatelessWidget {
  const ProgressSheet({
    required this.label,
    super.key,
    this.progress,
    this.onCancel,
  });

  final String label;
  // null → indeterminate; 0.0–1.0 → determinate
  final double? progress;
  final VoidCallback? onCancel;

  static Future<void> show(
    BuildContext context, {
    required String label,
    double? progress,
    VoidCallback? onCancel,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => ProgressSheet(label: label, progress: progress, onCancel: onCancel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          if (progress != null)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 300),
              builder: (context, val, child) => CircularProgressIndicator(value: val),
            )
          else
            const CircularProgressIndicator(),
          const SizedBox(height: 20),
          Text(label, style: theme.textTheme.titleMedium),
          if (progress != null) ...[
            const SizedBox(height: 8),
            Text(
              '${(progress! * 100).toStringAsFixed(0)}%',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (onCancel != null) ...[
            const SizedBox(height: 20),
            TextButton(onPressed: onCancel, child: const Text('Cancel')),
          ],
        ],
      ),
    );
  }
}
