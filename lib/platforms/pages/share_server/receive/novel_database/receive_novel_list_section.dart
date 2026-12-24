import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/controller/i_controller.dart';
import 'package:than_reader/core/utils/platform_util.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';
import 'package:than_reader/platforms/pages/novel/novel_controller.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/novel_download_menu.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/novel_downloader_dialog.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/receive_novel_grid_item.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/share_novel_state.dart';
import 'package:than_reader/ui/build_context_x.dart';
import 'package:than_reader/ui/dialog/confirm_alert_dialog.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_)=> _init());
  }

  void _init() async {
    if (_novelCon.list.isEmpty) {
      await _novelCon.fetchList();
    }
    if (!mounted) return;
    setState(() {});
  }

  void _onClicked(NovelFile file) async {
    await NovelDownloadMenu.show(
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
            '${file.name}.${file.ext}',
          );
          if (!mounted) return;
          await NovelDownloaderDialog.show(
            context,
            hostUr: hostUr,
            file: file,
            outPath: outPath,
          );
          await _novelCon.fetchList();
        },
      ),
    );
  }

  final _novelCon = NovelController();

  bool _onExists(NovelFile file) {
    if (_novelCon.list.isNotEmpty) {
      return _novelCon.list.any((e) => e.id == file.id);
    }
    return false;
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
            if (state.list.isNotEmpty) _emptyList(context, state),

            if (state.list.isNotEmpty) _novelList(list),
          ],
        );
      },
    );
  }

  SliverToBoxAdapter _emptyList(BuildContext context, ShareNovelState state) {
    return SliverToBoxAdapter(
      child: Container(
        margin: .only(bottom: 12),
        child: Row(
          spacing: 10,
          children: [
            Text('Novel Databases', style: context.textTheme.headlineMedium),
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
    );
  }

  Widget _novelList(List<NovelFile> list) {
    return StreamBuilder(
      stream: _novelCon.events.whereType<NovelControllerStateChanged>(),
      builder: (context, asyncSnapshot) {
        return SliverGrid.builder(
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
            exists: _onExists,
          ),
        );
      },
    );
  }
}
