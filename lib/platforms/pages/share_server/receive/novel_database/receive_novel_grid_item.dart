import 'package:material_ui/material_ui.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';
import 'package:than_reader/platforms/pages/share_server/receive/components/share_image.dart';
import 'package:than_reader/ui/index.dart';

class ReceiveNovelGridItem extends StatelessWidget {
  const new({
    super.key,
    required this.connectAddress,
    required this.file,
    required this.onClicked,
    required this.exists,
  });
  final String connectAddress;
  final NovelFile file;
  final void Function(NovelFile file) onClicked;
  final bool Function(NovelFile file) exists;

  @override
  Widget build(BuildContext context) {
    final col = Theme.of(context).colorScheme;
    return InkWell(
      mouseCursor: SystemMouseCursors.click,
      borderRadius: .circular(15),
      onTap: () => onClicked(file),
      child: Container(
        padding: .all(8),
        decoration: BoxDecoration(borderRadius: .circular(15)),
        child: Stack(
          children: [
            Positioned.fill(
              child: ShareImage(
                url: 'http://$connectAddress/api/novel-cover/${file.id}',
              ),
            ),
            if (exists(file))
              Positioned(
                right: 2,
                top: 3,
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colorScheme.onTertiary,
                    borderRadius: .circular(14),
                  ),
                  child: Icon(
                    Icons.download_done_outlined,
                    color: context.colorScheme.tertiary,
                  ),
                ),
              ),
            Positioned(left: 0, right: 0, bottom: 0, child: _content(col)),
          ],
        ),
      ),
    );
  }

  Widget _content(ColorScheme col) {
    return Container(
      padding: .symmetric(vertical: 5, horizontal: 8),
      decoration: BoxDecoration(
        color: col.surfaceContainer.withValues(alpha: .65),
      ),
      child: Text(
        file.name,
        maxLines: 2,
        overflow: .ellipsis,
        textAlign: .center,
        style: TextStyle(color: col.onSurface, fontSize: 14, fontWeight: .w600),
      ),
    );
  }
}
