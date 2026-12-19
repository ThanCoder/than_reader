import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/platforms/components/reader_type_icon.dart';
import 'package:than_reader/ui/build_context_x.dart';

import '../components/share_image.dart';

class ReceiveReaderFileGridItem extends StatelessWidget {
  const new({
    super.key,
    required this.file,
    required this.host,
    required this.onClicked, required this.onExists,
  });
  final ReaderFile file;
  final String host;
  final void Function(ReaderFile file) onClicked;
  final bool Function(ReaderFile file) onExists;

  @override
  Widget build(BuildContext context) {
    final col = Theme.of(context).colorScheme;
    return InkWell(
      mouseCursor: SystemMouseCursors.click,
      borderRadius: .circular(15),
      onTap: () {
        onClicked(file);
      },
      child: Container(
        padding: .all(8),
        decoration: BoxDecoration(borderRadius: .circular(15)),
        child: Stack(
          children: [
            Positioned.fill(
              child: ShareImage(
                url: 'http://$host/api/thumbnail/${file.configId}',
              ),
            ),
            if(onExists(file))
            Positioned(
              left: 3,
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
            Positioned(right: 0, top: 0, child: ReaderTypeIcon(file: file)),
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
