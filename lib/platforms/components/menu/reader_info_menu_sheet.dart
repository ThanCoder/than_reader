import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/core/utils/app_utils.dart';
import 'package:than_reader/core/reader_config/reader_config_util.dart';
import 'package:than_reader/core/utils/util_ext.dart';
import 'package:than_reader/platforms/pages/fav/fav_label.dart';
import 'package:than_reader/platforms/components/reader_cover_file.dart';

class ReaderInfoMenuSheet extends StatefulWidget {
  const ReaderInfoMenuSheet({super.key, required this.file});

  final ReaderFile file;

  @override
  State<ReaderInfoMenuSheet> createState() => _ReaderInfoMenuSheetState();

  static Future<void> show(
    BuildContext context, {
    required ReaderFile file,
  }) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => ReaderInfoMenuSheet(file: file),
    );
  }
}

class _ReaderInfoMenuSheetState extends State<ReaderInfoMenuSheet> {
  double? progress;
  int page = 0;
  int totalPage = 0;

  ColorScheme get col => Theme.of(context).colorScheme;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    if (widget.file.type != ReaderFileType.pdf) return;

    final res = await ReaderConfigUtil.instance.getPdfConfig(widget.file);

    if (!mounted || !res.isOk) return;

    final cf = res.unwrap();

    if (cf.totalPage <= 0) return;

    setState(() {
      page = cf.page;
      totalPage = cf.totalPage;
      progress = (cf.page / cf.totalPage).clamp(0.0, 1.0);
    });
  }

  Future<void> _copy(String value) async {
    await AppUtil.instance.copyText(value);
  }

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          // Header
          _header(),

          // Reading progress
          if (progress != null) _configProgress(),

          // File information
          _sectionTitle('File Information'),

          Column(
            spacing: 4,
            children: [
              _menuTile(
                'Name',
                widget.file.name,
                icon: Icons.title_rounded,
                onTap: () => _copy(widget.file.name),
              ),
              _menuTile(
                'Size',
                widget.file.size.fileSizeLabel(),
                icon: Icons.sd_card_outlined,
              ),
              _menuTile(
                'Modified',
                widget.file.date.formatFullDate(),
                icon: Icons.calendar_month_outlined,
              ),
              _menuTile(
                'Type',
                widget.file.type.label,
                icon: Icons.category_outlined,
              ),
              _menuTile(
                'Config ID',
                widget.file.configId,
                icon: Icons.fingerprint_rounded,
                onTap: () => _copy(widget.file.configId),
              ),
            ],
          ),

          // Storage
          _sectionTitle('Storage Location'),

          _pathTile(),

          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 112,
          height: 144,
          decoration: BoxDecoration(
            color: col.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: col.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: col.shadow.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: ReaderCoverFile(file: widget.file),
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.file.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              FavLabel(file: widget.file),

              const SizedBox(height: 12),

              Row(
                children: [
                  Icon(
                    Icons.folder_outlined,
                    size: 16,
                    color: col.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.file.parentPath.onlyName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: col.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: col.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.bold, color: col.onSurface),
        ),
      ],
    );
  }

  Widget _configProgress() {
    final percent = (progress ?? 0) * 100;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: col.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: col.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories_rounded, color: col.onPrimaryContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Reading Progress',
                  style: TextStyle(
                    color: col.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${percent.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: col.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: col.onPrimaryContainer.withValues(alpha: 0.12),
              color: col.primary,
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Page $page',
                style: TextStyle(
                  color: col.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Total $totalPage pages',
                style: TextStyle(
                  color: col.onPrimaryContainer.withValues(alpha: 0.75),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _menuTile(
    String title,
    String text, {
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Material(
      color: col.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        mouseCursor: onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: col.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: col.onSurfaceVariant),
              const SizedBox(width: 14),

              Text(
                title,
                style: TextStyle(
                  color: col.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  text,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: col.onSurface, fontSize: 13),
                ),
              ),

              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(Icons.copy_rounded, size: 16, color: col.onSurfaceVariant),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _pathTile() {
    return Material(
      color: col.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _copy(widget.file.path),
        mouseCursor: SystemMouseCursors.click,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: col.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                children: [
                  Icon(Icons.link_rounded, size: 19, color: col.primary),
                  const SizedBox(width: 10),
                  Text(
                    'File Path',
                    style: TextStyle(
                      color: col.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.copy_rounded,
                    size: 17,
                    color: col.onSurfaceVariant,
                  ),
                ],
              ),

              SelectableText(
                widget.file.path,
                style: TextStyle(
                  color: col.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
