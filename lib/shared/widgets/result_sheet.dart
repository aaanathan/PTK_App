import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart' as share;

class ResultSheet extends StatelessWidget {
  const ResultSheet({
    required this.outputFiles,
    super.key,
    this.subject,
    this.onSave,
    this.onDone,
  });

  final List<File> outputFiles;
  final String? subject;
  final VoidCallback? onSave;
  final VoidCallback? onDone;

  static Future<void> show(
    BuildContext context, {
    required List<File> outputFiles,
    String? subject,
    VoidCallback? onSave,
    VoidCallback? onDone,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) => ResultSheet(
        outputFiles: outputFiles,
        subject: subject,
        onSave: onSave,
        onDone: onDone,
      ),
    );
  }

  Future<void> _share() async {
    final xFiles = outputFiles.map((f) => share.XFile(f.path)).toList();
    await share.SharePlus.instance.share(
      share.ShareParams(
        files: xFiles,
        subject: subject ?? 'File from PrivacyToolKit',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final totalSize = outputFiles.fold<int>(
      0,
      (sum, f) => sum + (f.existsSync() ? f.lengthSync() : 0),
    );
    final sizeMb = (totalSize / (1024 * 1024)).toStringAsFixed(2);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 28,
            backgroundColor: colorScheme.primaryContainer,
            child: Icon(Icons.check_rounded, color: colorScheme.onPrimaryContainer, size: 32),
          ),
          const SizedBox(height: 12),
          Text('Done!', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            outputFiles.length == 1
                ? '1 file created • $sizeMb MB'
                : '${outputFiles.length} files created • $sizeMb MB total',
            style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('Share'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onDone ?? () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
