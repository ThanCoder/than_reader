import 'package:flutter/widgets.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/core/utils/platform_util.dart';
import 'package:than_reader/platforms/pages/share_server/receive/share_download_menu.dart';
import 'package:than_reader/platforms/pages/share_server/receive/share_downloader_dialog.dart';

import 'share_grid_item.dart';

class ShareGridList extends StatefulWidget {
  const new({super.key, required this.list, required this.connectAddress});
  final List<ReaderFile> list;
  final String? connectAddress;

  @override
  State<ShareGridList> createState() => _ShareGridListState();
}

class _ShareGridListState extends State<ShareGridList> {
  void download(ReaderFile file) async {
    await ShareDownloadMenu.show(
      context,
      file: file,
      props: .new(
        onDownload: () async {
          final hostUr = 'http://${widget.connectAddress}';
          final outPath = await PlatformUtil.getOutPath(
            '${file.name}.${file.type.extname}',
          );
          if (!mounted) return;
          await ShareDownloaderDialog.show(
            context,
            hostUr: hostUr,
            file: file,
            outPath: outPath,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: .68,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: widget.list.length,
      itemBuilder: (context, index) {
        final file = widget.list[index];
        return ShareGridItem(
          file: file,
          host: widget.connectAddress!,
          onClicked: download,
        );
      },
    );
  }
}
