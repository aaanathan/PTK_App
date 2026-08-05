import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:ptk_app/shared/widgets/preview_sheet.dart';
import 'package:share_plus/share_plus.dart' as share;

class ResultSheet extends StatelessWidget {
  const ResultSheet({
    required this.outputFiles,
    super.key,
    this.subject,
    this.onSave,
    this.onDone,
    this.originalFile,
  });

  final List<File> outputFiles;
  final String? subject;
  final VoidCallback? onSave;
  final VoidCallback? onDone;
  final File? originalFile;

  static Future<void> show(
    BuildContext context, {
    required List<File> outputFiles,
    String? subject,
    VoidCallback? onSave,
    VoidCallback? onDone,
    File? originalFile,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (_) => ResultSheet(
        outputFiles: outputFiles,
        subject: subject,
        onSave: onSave,
        onDone: onDone,
        originalFile: originalFile,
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

  bool _canPreviewType(String path) {
    final ext = path.toLowerCase();
    return ext.endsWith('.pdf') ||
        ext.endsWith('.jpg') ||
        ext.endsWith('.jpeg') ||
        ext.endsWith('.png') ||
        ext.endsWith('.webp') ||
        ext.endsWith('.bmp') ||
        ext.endsWith('.mp3') ||
        ext.endsWith('.m4a') ||
        ext.endsWith('.wav') ||
        ext.endsWith('.ogg') ||
        ext.endsWith('.mp4') ||
        ext.endsWith('.mov') ||
        ext.endsWith('.mkv') ||
        ext.endsWith('.avi') ||
        ext.endsWith('.webm');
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

    final canPreview = outputFiles.isNotEmpty && _canPreviewType(outputFiles.first.path);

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
          if (canPreview) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  final path = outputFiles.first.path.toLowerCase();
                  PreviewType type;
                  if (path.endsWith('.pdf')) {
                    type = PreviewType.pdf;
                  } else if (path.endsWith('.mp3') || path.endsWith('.m4a') || path.endsWith('.wav') || path.endsWith('.ogg')) {
                    type = PreviewType.audio;
                  } else if (path.endsWith('.mp4') || path.endsWith('.mov') || path.endsWith('.mkv') || path.endsWith('.avi') || path.endsWith('.webm')) {
                    type = PreviewType.video;
                  } else {
                    type = PreviewType.image;
                  }
                  PreviewSheet.show(
                    context,
                    originalFile: originalFile,
                    previewFile: outputFiles.first,
                    type: type,
                  );
                },
                icon: const Icon(Icons.visibility_rounded),
                label: const Text('Preview Changes'),
              ),
            ),
            const SizedBox(height: 12),
          ],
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
                  onPressed: () async {
                    if (onSave != null) {
                      Navigator.of(context).pop();
                      onSave!();
                    } else {
                      await _genericSave(context);
                    }
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (onDone != null) {
                onDone!();
              }
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _genericSave(BuildContext context) async {
    if (outputFiles.isEmpty) return;

    try {
      if (outputFiles.length == 1) {
        final file = outputFiles.first;
        final fileName = p.basename(file.path);
        final bytes = await file.readAsBytes();

        String? resultPath;
        try {
          resultPath = await FilePicker.platform.saveFile(
            dialogTitle: 'Save File',
            fileName: fileName,
            bytes: bytes,
          );
        } catch (_) {
          resultPath = null;
        }

        if (resultPath != null) {
          final destFile = File(resultPath);
          try {
            if (!destFile.existsSync() || destFile.lengthSync() == 0) {
              await destFile.writeAsBytes(bytes);
            }
          } catch (_) {}

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Saved: ${p.basename(resultPath)}'),
                backgroundColor: Colors.green,
                action: SnackBarAction(
                  label: 'SHARE',
                  textColor: Colors.white,
                  onPressed: () {
                    share.SharePlus.instance.share(
                      share.ShareParams(
                        files: [share.XFile(destFile.existsSync() ? destFile.path : file.path)],
                        subject: 'File from PrivacyToolKit',
                      ),
                    );
                  },
                ),
              ),
            );
            Navigator.of(context).pop();
            if (onDone != null) {
              onDone!();
            }
          }
          return;
        }

        // Fallback to public Downloads or documents directory
        final destFile = await _saveToPublicDownloads(file, fileName);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved to Downloads: ${p.basename(destFile.path)}'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'SHARE',
                textColor: Colors.white,
                onPressed: () {
                  share.SharePlus.instance.share(
                    share.ShareParams(
                      files: [share.XFile(destFile.path)],
                      subject: 'File from PrivacyToolKit',
                    ),
                  );
                },
              ),
            ),
          );
          Navigator.of(context).pop();
          if (onDone != null) {
            onDone!();
          }
        }
      } else {
        final List<File> savedFiles = [];
        for (final file in outputFiles) {
          final fileName = p.basename(file.path);
          final destFile = await _saveToPublicDownloads(file, fileName);
          savedFiles.add(destFile);
        }

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved ${savedFiles.length} files to Downloads'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'SHARE ALL',
                textColor: Colors.white,
                onPressed: () {
                  share.SharePlus.instance.share(
                    share.ShareParams(
                      files: savedFiles.map((f) => share.XFile(f.path)).toList(),
                      subject: 'Files from PrivacyToolKit',
                    ),
                  );
                },
              ),
            ),
          );
          Navigator.of(context).pop();
          if (onDone != null) {
            onDone!();
          }
        }
      }
    } catch (e) {
      try {
        final file = outputFiles.first;
        final docsDir = await getApplicationDocumentsDirectory();
        final destPath = p.join(docsDir.path, p.basename(file.path));
        final destFile = await file.copy(destPath);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved: ${p.basename(destFile.path)}'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'SHARE',
                textColor: Colors.white,
                onPressed: () {
                  share.SharePlus.instance.share(
                    share.ShareParams(
                      files: [share.XFile(destFile.path)],
                      subject: 'File from PrivacyToolKit',
                    ),
                  );
                },
              ),
            ),
          );
          Navigator.of(context).pop();
          if (onDone != null) onDone!();
        }
      } catch (err) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save: $err'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }

  Future<File> _saveToPublicDownloads(File file, String fileName) async {
    Directory? targetDir;

    if (Platform.isAndroid) {
      final publicDownload = Directory('/storage/emulated/0/Download');
      if (publicDownload.existsSync()) {
        targetDir = publicDownload;
      } else {
        final dirs = await getExternalStorageDirectories(type: StorageDirectory.downloads);
        if (dirs != null && dirs.isNotEmpty) {
          targetDir = dirs.first;
        }
      }
    }

    targetDir ??= await getApplicationDocumentsDirectory();

    var destFile = File(p.join(targetDir.path, fileName));
    var counter = 1;
    final base = p.basenameWithoutExtension(fileName);
    final ext = p.extension(fileName);
    while (destFile.existsSync()) {
      destFile = File(p.join(targetDir.path, '${base}_$counter$ext'));
      counter++;
    }

    return file.copy(destFile.path);
  }
}
