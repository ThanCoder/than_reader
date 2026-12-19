import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';
import 'package:than_reader/ui/components/scrollable_columm.dart';

class NovelInfoSheet extends StatelessWidget {
  const NovelInfoSheet({super.key, required this.file});

  final NovelFile file;

  static Future<void> show(BuildContext context, NovelFile file) =>
      showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        builder: (context) => NovelInfoSheet(file: file),
      );

  String get formattedSize {
    const units = ['B', 'KB', 'MB', 'GB'];

    double size = file.size.toDouble();
    var unitIndex = 0;

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    return '${size.toStringAsFixed(unitIndex == 0 ? 0 : 2)} ${units[unitIndex]}';
  }

  String get formattedDate {
    final d = file.date;

    return '${d.year}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  Future<void> copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final col = theme.colorScheme;

    return ScrollableColumn(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: col.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                color: col.onPrimaryContainer,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      _Tag(
                        label: file.ext.toUpperCase(),
                        color: col.secondaryContainer,
                        foreground: col.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formattedSize,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: col.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // File details
        _SectionTitle(title: 'File Information'),

        const SizedBox(height: 10),

        _InfoTile(
          icon: Icons.insert_drive_file_outlined,
          title: 'File Name',
          value: file.name,
          onCopy: () => copy(context, file.name),
        ),

        _InfoTile(
          icon: Icons.extension_outlined,
          title: 'Extension',
          value: file.ext,
        ),

        _InfoTile(
          icon: Icons.data_usage_outlined,
          title: 'File Size',
          value: formattedSize,
        ),

        _InfoTile(
          icon: Icons.calendar_today_outlined,
          title: 'Modified Date',
          value: formattedDate,
        ),

        const SizedBox(height: 20),

        // Storage details
        _SectionTitle(title: 'Storage Information'),

        const SizedBox(height: 10),

        _InfoTile(
          icon: Icons.folder_outlined,
          title: 'File Path',
          value: file.path,
          onCopy: () => copy(context, file.path),
        ),

        _InfoTile(
          icon: Icons.fingerprint,
          title: 'File ID',
          value: file.id,
          onCopy: () => copy(context, file.id),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onCopy,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final col = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: col.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: col.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 18),
              tooltip: 'Copy',
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.color,
    required this.foreground,
  });

  final String label;
  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
