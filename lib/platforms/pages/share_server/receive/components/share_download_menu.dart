import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:than_reader/ui/build_context_x.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/ui/components/scrollable_columm.dart';
import 'package:than_reader/ui/components/t_list_tile.dart';
import 'package:than_reader/ui/components/t_text.dart';

class ShareDownloadMenuProps {
  final VoidCallback onDownload;
  const new({required this.onDownload});
}

class ShareDownloadMenu extends StatefulWidget {
  const new({super.key, required this.file, required this.props});
  final ReaderFile file;
  final ShareDownloadMenuProps props;

  @override
  State<ShareDownloadMenu> createState() => _ShareDownloadMenuState();

  static Future<void> show(
    BuildContext context, {
    required ReaderFile file,
    required ShareDownloadMenuProps props,
  }) {
    return showModalBottomSheet<ReaderFile>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => ShareDownloadMenu(file: file, props: props),
    );
  }
}

class _ShareDownloadMenuState extends State<ShareDownloadMenu> {
  @override
  Widget build(BuildContext context) {
    return ScrollableColumn(
      children: [
        TListTile.colorSchemeStyle(
          context,
          title: TText.small(widget.file.name),
          props: .new(leading: Icon(Icons.title_outlined)),
        ),
        TListTile.colorSchemeStyle(
          context,
          title: TText.small(widget.file.configId),
          props: .new(leading: Icon(Icons.fingerprint_outlined)),
        ),
        TListTile.colorSchemeStyle(
          context,
          title: TText.small(widget.file.date.formatDate()),
          props: .new(leading: Icon(Icons.date_range_outlined)),
        ),
        TListTile.colorSchemeStyle(
          context,
          title: TText.small(widget.file.size.fileSizeLabel()),
          props: .new(leading: Icon(Icons.storage_outlined)),
        ),
        // TListTile.colorSchemeStyle(
        //   context,
        //   title: TText.small(widget.file.),
        //   props: .new(leading: Icon(Icons.storage_outlined)),
        // ),
        TListTile.colorSchemeStyle(
          context,
          props: .new(
            leading: Icon(Icons.download),
            trailing: Icon(Icons.arrow_forward_ios_outlined),
          ),
          title: TText.heading('Download'),
          onTap: () {
            context.pop();
            widget.props.onDownload();
          },
        ),
        SizedBox(height: 30),
      ],
    );
  }
}
