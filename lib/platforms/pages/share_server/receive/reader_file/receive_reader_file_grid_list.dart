import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/controller/all_files/all_file_controller.dart';
import 'package:than_reader/core/controller/i_controller.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/core/utils/platform_util.dart';
import 'package:than_reader/platforms/pages/share_server/receive/components/share_download_menu.dart';
import 'package:than_reader/platforms/pages/share_server/receive/components/share_downloader_dialog.dart';
import 'package:than_reader/ui/index.dart';

import 'receive_reader_file_grid_item.dart';

class ReceiveReaderFileGridList extends StatefulWidget {
  const new({super.key, required this.list, required this.connectAddress});
  final List<ReaderFile> list;
  final String? connectAddress;

  @override
  State<ReceiveReaderFileGridList> createState() =>
      _ReceiveReaderFileGridListState();
}

class _ReceiveReaderFileGridListState extends State<ReceiveReaderFileGridList> {
  void download(ReaderFile file) async {
    await ShareDownloadMenu.show(
      context,
      file: file,
      props: .new(
        onDownload: () async {
          final exists = _onExists(file);
          if (exists) {
            final conf = await showConfirmDialog(
              context,
              'Want To Download?',
              title: 'Download Confirm',
              confirmText: 'Override Download',
            );
            if (!conf) return;
          }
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
          await _allFileCon.loadAll();
        },
      ),
    );
  }

  late final _allFileCon = ControllerManager.read<AllFileController>();

  bool _onExists(ReaderFile file) {
    if (_allFileCon.list.isNotEmpty) {
      return _allFileCon.list.any((e) => e.configId == file.configId);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            margin: .only(bottom: 12),
            child: Row(
              spacing: 10,
              children: [
                Text('Reader Files', style: context.textTheme.headlineMedium),
                Text(
                  '${widget.list.length}',
                  style: context.textTheme.headlineMedium?.copyWith(
                    color: context.colorScheme.tertiary,
                  ),
                ),
                // FilledButton.icon(
                //   onPressed: () {},
                //   label: Text('SeeAll'),
                //   icon: Icon(Icons.arrow_forward_ios_outlined),
                // ),
              ],
            ),
          ),
        ),
        _listWidget(),
      ],
    );
  }

  Widget _listWidget() {
    return StreamBuilder(
      stream: _allFileCon.events.whereType<AllFileControllerLoaded>(),
      builder: (context, asyncSnapshot) {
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
            return ReceiveReaderFileGridItem(
              file: file,
              host: widget.connectAddress!,
              onClicked: download,
              onExists: _onExists,
            );
          },
        );
      },
    );
  }
}
