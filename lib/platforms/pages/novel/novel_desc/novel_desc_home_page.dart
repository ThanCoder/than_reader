import 'dart:typed_data';

import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:dual_store/dual_store.dart';
import 'package:expandable_text/expandable_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/controller/i_controller.dart';
import 'package:than_reader/platforms/pages/novel/novel_desc/novel_desc_controller.dart';
import 'package:than_reader/platforms/pages/novel/novel_desc/novel_desc_menu_sheet.dart';
import 'package:than_reader/platforms/pages/novel/novel_config_controller.dart';
import 'package:than_reader/platforms/pages/novel/novel_util.dart';
import 'package:than_reader/platforms/pages/novel/routes.dart';
import 'package:than_reader/platforms/pages/novel/server/novel_server_home.dart';
import 'package:than_reader/ui/build_context_x.dart';
import 'package:than_reader/const_keys.dart';
import 'package:than_reader/platforms/pages/novel/db_compact_menu.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_chapter.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_desc.dart';
import 'package:than_reader/platforms/pages/novel/novel_desc/novel_chapter_sliver_list.dart';
import 'package:than_reader/platforms/pages/novel/forms/novel_edit_form.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';
import 'package:than_reader/ui/dialog/index.dart';
import 'package:url_launcher/url_launcher_string.dart';

class NovelDescHomePage extends StatefulWidget {
  const new({super.key, required this.file});
  final NovelFile file;

  @override
  State<NovelDescHomePage> createState() => NovelDescHomePageState();
}

class NovelDescHomePageState extends State<NovelDescHomePage> {
  @override
  void initState() {
    db.registerAdapter(NovelDescAdapter());
    db.registerAdapter(NovelChapterAdapter());
    init();
    super.initState();
  }

  @override
  void dispose() {
    db.dispose();
    _novelCfController.saveRecentStorage();
    _con.dispose();
    super.dispose();
  }

  final db = DualStore();
  late final DuBox<NovelDesc> descBox = db.getBox<NovelDesc>();
  late final DuBox<NovelChapter> chapterBox = db.getBox();
  late final imageBox = db.imageBox;
  int descId = -1;
  NovelDesc? desc;
  int imgDataId = -1;
  Uint8List? _imgData;
  final _novelCfController = NovelConfigController.instance;
  final _con = NovelDescController();
  final _scrollController = ScrollController();

  Future<void> init() async {
    await db.open(widget.file.path);
    final descList = await descBox.getAll();
    if (descList.isNotEmpty) {
      desc = descList.first;
      descId = descList.first.generatedId;
    }
    final img = await imageBox.getOne();
    if (img != null) {
      final bytes = await img.imageData;
      if (bytes != null) {
        _imgData = bytes;
        imgDataId = img.generatedId;
      }
    }
    if (!mounted) return;
    setState(() {});

    if (desc != null && desc!.id.isEmpty) {
      final conf = await showConfirmDialog(
        context,
        barrierDismissible: false,
        title: 'အရေးကြီးတယ်!',
        'Novel Id is Empty!.\nNeed To Add ID!',
        confirmText: 'Edit Novel',
      );
      if (!conf) return;
      _editDesc();
    }
    if (desc != null) {
      await _novelCfController.loadInit(desc!.id);
    }
  }

  void _editDesc() async {
    final formRes = await context.pushMaterialPageRoute<NovelEditFormResp>(
      builder: (mainCtx) => NovelEditForm(
        desc: desc ?? .empty(),
        imgData: _imgData,
        allTags: novelAllTags,
      ),
    );
    if (!mounted) return;
    if (formRes == null) return;
    desc = formRes.desc;
    _imgData = formRes.cover;

    // new
    if (descId == -1) {
      final res = await descBox.add(desc!);
      if (res.isOk) {
        descId = res.unwrap().generatedId;
      }
    } else {
      // update
      await descBox.updateById(descId, value: desc!);
    }
    if (desc != null) {
      await _novelCfController.loadInit(desc!.id);
    }
    setState(() {});
    // image
    final resImgType = formRes.type;
    if (resImgType == .none) return;
    if (resImgType == .delete) {
      await imageBox.deleteById(imgDataId);
      _imgData = null;
      // clear cache image
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      await NovelUtil.instance.getCoverCacheFile(widget.file).deleteSafe();
      if (!mounted) return;
      setState(() {});
      return;
    }

    if (resImgType == .update) {
      if (imgDataId == -1) {
        await imageBox.add(.bytes(_imgData!, name: 'cover', ext: 'png'));
      } else {
        await imageBox.updateById(
          imgDataId,
          file: .bytes(_imgData!, name: 'cover', ext: 'png'),
        );
      }
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      // override cache image
      await NovelUtil.instance
          .getCoverCacheFile(widget.file)
          .writeAsBytes(_imgData!);

      if (!mounted) return;
      setState(() {});
      return;
    }
  }

  void _datebaseCompact() async {
    await DBCompactMenu.show(context, db);
  }

  void _onGoServerPage() async {
    if (desc == null) return;
    await context.push(
      builder: (context) => NovelServerHome(novelStore: db, desc: desc!),
    );
  }

  void showMenu() async {
    NovelDescMenuSheet.show(
      context,
      .new(
        onEdit: _editDesc,
        onCompact: _datebaseCompact,
        showCompactTile: () => db.state.deletedCount > 0,
        onNewChapter: () {
          goChapterFormPage(context, box: chapterBox, lang: null);
        },
        onGoServerPage: _onGoServerPage,
      ),
    );
  }

  void _jumpLastMark() {
    if (!_scrollController.hasClients) return;
    final index = _con.novelChapterSliverListState.scrollToItemPos;
    final itemHeight = _con.novelChapterSliverListState.itemHeight;
    final separatorHeight = _con.novelChapterSliverListState.separatorHeight;
    final headerHeight = _con.headerHeight;
    // print('index: $index - itemHeight: $itemHeight');
    final offset = (index * (itemHeight + separatorHeight)) + headerHeight;
    _scrollController.animateTo(
      offset.clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  ColorScheme get col => Theme.of(context).colorScheme;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _con.events.whereType<NovelDescControllerHasJumpLastMark>(),
      builder: (context, asyncSnapshot) {
        return Scaffold(
          body: _body,
          floatingActionButton: !_con.novelChapterSliverListState.hasLastMark
              ? null
              : FloatingActionButton(
                  onPressed: _jumpLastMark,
                  child: Icon(Icons.gps_fixed_outlined),
                ),
        );
      },
    );
  }

  Widget get _body {
    return StreamBuilder(
      stream: db.events.open,
      builder: (context, asyncSnapshot) {
        if (!db.opened) {
          return Center(child: CircularProgressIndicator.adaptive());
        }
        return RefreshIndicator.adaptive(
          onRefresh: init,
          child: CustomScrollView(
            controller: _scrollController,
            physics: AlwaysScrollableScrollPhysics(),
            slivers: [
              _appbar(),
              SliverPadding(
                padding: .symmetric(vertical: 10, horizontal: 5),
                sliver: _descWidget,
              ),

              if (desc != null)
                SliverPadding(
                  padding: .symmetric(vertical: 10, horizontal: 15),
                  sliver: NovelChapterSliverList(
                    db: db,
                    desc: desc!,
                    descController: _con,
                  ),
                ),
              SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        );
      },
    );
  }

  SliverAppBar _appbar() {
    return SliverAppBar(
      snap: true,
      floating: true,
      pinned: false,
      title: Text(
        desc != null ? desc!.title : widget.file.name,
        style: TextStyle(fontSize: 18),
      ),
      actions: [
        if (TPlatform.isDesktop)
          IconButton(onPressed: init, icon: Icon(Icons.refresh_outlined)),
        IconButton(onPressed: showMenu, icon: Icon(Icons.more_vert_outlined)),
      ],
    );
  }

  Widget get _descWidget {
    final data = desc;

    if (data == null) {
      return SliverFillRemaining(
        child: Center(
          child: TextButton(
            onPressed: _editDesc,
            child: const Text('Add Description'),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList.list(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth <= 500;
              if (isMobile) {
                return Wrap(
                  crossAxisAlignment: .center,
                  alignment: .center,
                  children: [
                    // Image placeholder
                    _coverImage(width: 200, height: 220),

                    const SizedBox(width: 16),

                    // Novel information
                    _coverContent(data),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: .start,
                children: [
                  // Image placeholder
                  _coverImage(),

                  const SizedBox(width: 16),

                  // Novel information
                  Expanded(child: _coverContent(data)),
                ],
              );
            },
          ),

          if (data.desc.isNotEmpty) const SizedBox(height: 24),

          // const SizedBox(height: 8),
          if (data.desc.isNotEmpty)
            ExpandableText(
              data.desc,
              expandText: 'More',
              collapseText: 'Less',
              collapseOnTextTap: true,
              maxLines: 5,
              linkColor: Colors.blue,
              style: TextStyle(fontSize: 16),
            ),

          if (data.tags.isNotEmpty) ...[
            const SizedBox(height: 24),

            const Text(
              'Tags',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final tag in data.tags) Chip(label: Text(tag))],
            ),
          ],

          if (data.urls.isNotEmpty) ...[
            const SizedBox(height: 24),

            const Text(
              'Sources',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            for (final url in data.urls)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.link),
                title: Text(url, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () {
                  launchUrlString(url);
                },
              ),
          ],
        ],
      ),
    );
  }

  ClipRRect _coverImage({double width = 120, double height = 175}) {
    Widget img = Icon(Icons.menu_book_outlined, size: 40);
    if (_imgData != null) {
      img = Image.memory(_imgData!);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: width,
        height: height,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(child: img),
      ),
    );
  }

  Column _coverContent(NovelDesc data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.title,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            height: 1.25,
          ),
        ),

        const SizedBox(height: 18),

        _infoItem(
          icon: Icons.person_outline,
          label: 'Author',
          value: data.author,
        ),

        _infoItem(
          icon: Icons.translate,
          label: 'Translator',
          value: data.translator,
        ),

        _infoItem(
          icon: Icons.face_outlined,
          label: 'Main Character',
          value: data.mc,
        ),
      ],
    );
  }

  Widget _infoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    if (value.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
