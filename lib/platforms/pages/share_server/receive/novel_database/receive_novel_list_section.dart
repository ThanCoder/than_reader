import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/controller/i_controller.dart';
import 'package:than_reader/core/utils/platform_util.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/novel_download_menu.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/novel_downloader_dialog.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/receive_novel_grid_item.dart';
import 'package:than_reader/ui/build_context_x.dart';

import '../share_receive_controller.dart';

class ReceiveNovelListSection extends StatefulWidget {
  const new({
    super.key,
    required this.connectAddress,
    required this.controller,
  });
  final String connectAddress;
  final ShareReceiveController controller;

  @override
  State<ReceiveNovelListSection> createState() =>
      _ReceiveNovelListSectionState();
}

class _ReceiveNovelListSectionState extends State<ReceiveNovelListSection> {
  bool _allShow = false;
  final int _takeLen = 4;

  void _onClicked(NovelFile file) async {
    await NovelDownloadMenu.show(
      context,
      file: file,
      props: .new(
        onDownload: () async {
          final hostUr = 'http://${widget.connectAddress}';
          final outPath = await PlatformUtil.getOutPath(
            '${file.name}.${file.name.extName}',
          );
          if (!mounted) return;
          await NovelDownloaderDialog.show(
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
    return StreamBuilder(
      stream: widget.controller.events
          .whereType<ShareReceiveControllerNovelLoaded>(),
      builder: (context, asyncSnapshot) {
        final state = widget.controller.novelState;
        final list = _allShow ? state.list : state.list.take(_takeLen).toList();
        return SliverMainAxisGroup(
          slivers: [
            if (state.isLoading)
              SliverToBoxAdapter(child: LinearProgressIndicator()),
            if (state.isError)
              SliverToBoxAdapter(
                child: Text(
                  state.message,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: Colors.red,
                  ),
                ),
              ),
            if (state.list.isNotEmpty)
              SliverToBoxAdapter(
                child: Container(
                  margin: .only(bottom: 12),
                  child: Row(
                    spacing: 10,
                    children: [
                      Text(
                        'Novel Databases',
                        style: context.textTheme.headlineMedium,
                      ),
                      Text(
                        '${state.list.length}',
                        style: context.textTheme.headlineMedium?.copyWith(
                          color: context.colorScheme.tertiary,
                        ),
                      ),
                      Spacer(),
                      if (state.list.length > _takeLen)
                        FilledButton.icon(
                          onPressed: () {
                            setState(() {
                              _allShow = !_allShow;
                            });
                          },
                          label: Text(_allShow ? 'Collpese' : 'SeeAll'),
                          icon: Icon(Icons.arrow_forward_ios_outlined),
                        ),
                    ],
                  ),
                ),
              ),

            if (state.list.isNotEmpty)
              SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  childAspectRatio: .68,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                itemCount: list.length,
                itemBuilder: (context, index) => ReceiveNovelGridItem(
                  connectAddress: widget.connectAddress,
                  file: list[index],
                  onClicked: _onClicked,
                ),
              ),
          ],
        );
      },
    );
  }
}
