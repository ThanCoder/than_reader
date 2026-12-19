import 'dart:async';

import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:dual_store/dual_store.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/controller/i_controller.dart';
import 'package:than_reader/platforms/pages/novel/bookmark/chapter_bookmark_action.dart';
import 'package:than_reader/platforms/pages/novel/bookmark/chapter_bookmark_toggle.dart';
import 'package:than_reader/platforms/pages/novel/bookmark/novel_bookmark_home.dart';
import 'package:than_reader/platforms/pages/novel/novel_desc/chapter_list_item_menu_sheet.dart';
import 'package:than_reader/platforms/pages/novel/novel_config_controller.dart';
import 'package:than_reader/platforms/pages/novel/novel_controller.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_desc.dart';
import 'package:than_reader/platforms/pages/novel/novel_desc/novel_desc_controller.dart';
import 'package:than_reader/platforms/pages/novel/routes.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_chapter.dart';
import 'package:than_reader/ui/index.dart';

class NovelChapterSliverList extends StatefulWidget {
  const new({
    super.key,
    required this.db,
    required this.desc,
    required this.descController,
  });
  final DualStore db;
  final NovelDesc desc;
  final NovelDescController descController;

  @override
  State<NovelChapterSliverList> createState() => _NovelChapterSliverListState();
  static ChapterLaguage lang = .myanmar;
}

class _NovelChapterSliverListState extends State<NovelChapterSliverList> {
  StreamSubscription? _sub;
  @override
  void initState() {
    super.initState();
    _sub = box.events.all.listen((event) {
      if (event is BoxAdded) {
        final val = event.value;
        if (val is NovelChapter) {
          _list.add(val);
          _currentLangs.add(val.lang);
          _onSort();
        }
      }
      if (event is BoxUpdated) {
        final val = event.value;
        if (val is NovelChapter) {
          final index = _list.indexWhere(
            (e) => e.generatedId == val.generatedId,
          );
          if (index == -1) return;
          _list[index] = val;
          if (!mounted) return;
          setState(() {});
        }
      }
      if (event is BoxDeleted) {
        final id = event.id;
        final index = _list.indexWhere((e) => e.generatedId == id);
        if (index == -1) return;
        _list.removeAt(index);
        if (!mounted) return;
        setState(() {});
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) => init());
  }

  @override
  void dispose() {
    _sub?.cancel();
    _saveConfigStorage();
    super.dispose();
  }

  DuBox<NovelChapter> get box => widget.db.getBox<NovelChapter>();
  List<NovelChapter> _list = [];
  final Set<ChapterLaguage> _currentLangs = {};
  final con = NovelController.instance;
  final configCon = NovelConfigController.instance;

  List<NovelChapter> get _currentChapterList {
    return _list.where((e) => e.lang == NovelChapterSliverList.lang).toList();
  }

  Future<void> init({bool autoChooseLang = true}) async {
    _currentLangs.clear();
    _list = await box.getAll();
    _list.sortChapter();

    for (var c in _list) {
      _currentLangs.add(c.lang);
    }
    if (autoChooseLang && _currentLangs.isNotEmpty) {
      NovelChapterSliverList.lang = _currentLangs.first;
    }

    if (!mounted) return;
    setState(() {});
    _onSort();

    _loadConfigStorage();
  }

  void _loadConfigStorage() async {
    await configCon.loadInit(widget.desc.id);
    _checkLastMark();
  }

  void _checkLastMark() async {
    int index = 0;
    for (var item in _currentChapterList) {
      final hasLastMark = configCon.existsRecentStorage(item);
      if (hasLastMark) {
        widget.descController.novelChapterSliverListState.hasLastMark =
            hasLastMark;
        widget.descController.novelChapterSliverListState.scrollToItemPos =
            index;
        widget.descController.addEvent(NovelDescControllerHasJumpLastMark());
        return;
      }
      index++;
    }
    widget.descController.novelChapterSliverListState.scrollToItemPos = -1;
    widget.descController.novelChapterSliverListState.hasLastMark = false;
    widget.descController.addEvent(NovelDescControllerHasJumpLastMark());
  }

  void _saveConfigStorage() async {
    await configCon.saveRecentStorage();
  }

  void _goChapterFormPage({NovelChapter? editChapter}) async {
    await goChapterFormPage(
      context,
      box: box,
      lang: editChapter == null
          ? NovelChapterSliverList.lang
          : editChapter.lang,
      editChapter: editChapter,
    );
  }

  void goReader(NovelChapter item) async {
    await goNovelChapterContentReader(context, box: box, item: item);
    // _recentStorage[item.lang] = item.generatedId;
    configCon.addRecentStorage(item);
    if (!mounted) return;
    setState(() {});
  }

  void showItemMenu(NovelChapter item) async {
    await ChapterListItemMenuSheet.show(
      context,
      item,
      props: ChapterListItemMenuProps(
        onEdit: () => _goChapterFormPage(editChapter: item),
        onCopyContentText: () async {
          final text = await item.getContentOrNull<String>();
          if (text == null) return;
          Clipboard.setData(.new(text: text));
        },
      ),
    );
    // _recentStorage[item.lang] = item.generatedId;
    configCon.addRecentStorage(item);
    if (!mounted) return;
    setState(() {});
  }

  // sort
  var _numberSort = SortItem(
    id: 1,
    title: 'Number',
    isTrue: true,
    trueTitle: 'Small To Big',
    falseTitle: 'Big To Small',
  );

  void _onSort() {
    if (_numberSort.isTrue) {
      _list.sortChapter(smToBg: true);
    } else {
      _list.sortChapter(smToBg: false);
    }
    _checkLastMark();
    if (!mounted) return;
    setState(() {});
  }

  ColorScheme get col => Theme.of(context).colorScheme;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _HeaderDelegate(
            height: 110,
            child: SizedBox(
              height: 110,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 15,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _header(),
                    const SizedBox(height: 10),
                    _langHeader(),
                  ],
                ),
              ),
            ),
          ),
        ),
        _listWidget(),
      ],
    );
  }

  Row _header() {
    return Row(
      spacing: 10,
      children: [
        Text(
          'Chapters',
          style: TextStyle(
            fontWeight: .w700,
            fontSize: 18,
            color: col.onSurface,
          ),
        ),
        Text(
          '${_currentChapterList.length}',
          style: TextStyle(
            fontWeight: .bold,
            fontSize: 20,
            color: col.tertiary,
          ),
        ),
        Spacer(),
        IconButton(
          onPressed: () => init(autoChooseLang: false),
          icon: Icon(Icons.refresh_outlined),
        ),
        // SizedBox(width: 10),
        IconButton(
          onPressed: _goChapterFormPage,
          icon: Icon(Icons.add_circle_outline_outlined),
        ),
        SortProviderDialog.buttonWidget(
          value: _numberSort,
          list: [_numberSort],
          title: 'Sort Number',
          onApply: (item) {
            _numberSort = item;
            _onSort();
          },
        ),
        // SizedBox(width: 10),
      ],
    );
  }

  Widget _langHeader() => SingleChildScrollView(
    scrollDirection: .horizontal,
    child: StreamBuilder(
      stream: configCon.events.whereType<ChapterBookmarkChanged>(),
      builder: (context, asyncSnapshot) {
        return Row(
          spacing: 5,
          children: [
            ..._currentLangs.map((e) => _langItem(e)),

            // bookmark
            if (configCon.bookmarks.isNotEmpty)
              ChapterBookmarkAction(
                onTap: () {
                  context.push(
                    builder: (context) =>
                        NovelBookmarkHome(controller: configCon, box: box),
                  );
                },
              ),
          ],
        );
      },
    ),
  );

  Widget _langItem(ChapterLaguage e, {double fontSize = 17}) {
    final selected = e == NovelChapterSliverList.lang;
    return GestureDetector(
      onTap: () {
        NovelChapterSliverList.lang = e;

        _onSort();
      },
      child: Container(
        padding: .symmetric(vertical: 4, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? col.primary : col.surfaceContainer,
          borderRadius: .circular(14),
        ),
        child: Text(
          e.label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: .w700,
            color: selected ? col.onPrimary : col.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _listWidget() {
    final list = _currentChapterList;
    if (list.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: FilledButton.tonalIcon(
            onPressed: _goChapterFormPage,
            label: Text('New Chapter'),
          ),
        ),
      );
    }
    final separatorHeight =
        widget.descController.novelChapterSliverListState.separatorHeight;
    return SliverList.separated(
      separatorBuilder: (context, index) => SizedBox(height: separatorHeight),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return listItem(index, item);
      },
    );
  }

  Widget listItem(int index, NovelChapter item) {
    final hasLastMark = configCon.existsRecentStorage(item);

    final bg = hasLastMark ? col.primaryContainer : col.surfaceContainerLow;

    final fg = hasLastMark ? col.onPrimaryContainer : col.onSurface;

    final border = hasLastMark ? col.primary : col.outlineVariant;

    return SizedBox(
      height: widget.descController.novelChapterSliverListState.itemHeight,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: border.withValues(alpha: hasLastMark ? 0.65 : 0.5),
            width: hasLastMark ? 1.3 : 1,
          ),
        ),
        child: InkWell(
          onSecondaryTap: () => showItemMenu(item),
          onTap: () => goReader(item),
          onLongPress: () => showItemMenu(item),
          mouseCursor: SystemMouseCursors.click,
          borderRadius: BorderRadius.circular(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 4,
                  children: [
                    // chapter
                    Row(
                      children: [
                        Text(
                          item.chapter.toString().replaceAll('.0', ''),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: fg,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 2,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            color: col.tertiary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            item.lang.label,
                            style: TextStyle(
                              color: col.onTertiary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: TextStyle(color: fg),
                    ),
                    Text(
                      item.date.formatDate(),
                      style: TextStyle(
                        color: col.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // const Spacer(),
              ChapterBookmarkToggle(item: item),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  const _HeaderDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _HeaderDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}
