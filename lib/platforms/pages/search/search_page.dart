import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:than_reader/core/controller/all_files/all_file_controller.dart';
import 'package:than_reader/core/controller/i_controller.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/platforms/components/reader_grid_item.dart';
import 'package:than_reader/platforms/components/menu/reader_item_menu_sheet.dart';
import 'package:than_reader/platforms/pages/search/search_config_result_page.dart';
import 'package:than_reader/router.dart';
import 'package:than_reader/ui/build_context_x.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  ColorScheme get col => Theme.of(context).colorScheme;

  final allC = ControllerManager.read<AllFileController>();
  List<ReaderFile> result = [];
  bool searching = false;
  Timer? _searchDelay;
  FocusNode focusNode = FocusNode();
  final searchController = TextEditingController();
  StreamSubscription? _sub;

  @override
  dispose() {
    focusNode.dispose();
    searchController.dispose();
    _sub?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    _sub = allC.events.whereType<AllFileControllerDeleted>().listen((event) {
      final index = result.indexWhere((e) => e.path == event.file.path);
      if (index == -1) return;
      result.removeAt(index);
      if (!mounted) return;
      setState(() {});
    });
    super.initState();
  }

  void onChanged(String value) {
    _searchDelay?.cancel();

    if (!searching) {
      setState(() {
        searching = true;
      });
    }
    if (value.isEmpty) {
      setState(() {
        searching = false;
      });
      return;
    }
    _searchDelay = Timer(Duration(milliseconds: 1200), () => search(value));
  }

  void search(String value) {
    result = allC.list.where((e) {
      final n = e.name.toUpperCase();
      final v = value.toUpperCase();
      return n.contains(v);
    }).toList();
    setState(() {
      searching = false;
    });
  }

  void onClicked(ReaderFile file) async {
    await goReaderModuleApp(context, file);
    if (!mounted) return;
    setState(() {});
  }

  void onRightClicked(ReaderFile file) async {
    ReaderItemMenuSheet.show(context, file: file);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: col.surface,
      appBar: AppBar(title: Text('Search Page')),
      body: _body(),
    );
  }

  Widget _body() {
    return CustomScrollView(
      slivers: [
        _searchWidget(),
        if (searching) SliverToBoxAdapter(child: LinearProgressIndicator()),
        if (result.isEmpty && searchController.text.isEmpty)
          StreamBuilder(
            stream: allC.events
                .whereType<AllFileControllerConfigStateChanged>(),
            builder: (context, asyncSnapshot) {
              return _bookConfigLableWidget();
            },
          ),

        if (result.isEmpty && searchController.text.isEmpty)
          _emptyQueryWidget('Search for something'),
        if (result.isEmpty && searchController.text.isNotEmpty)
          _emptyQueryWidget('Not Found!'),

        if (result.isNotEmpty) SliverToBoxAdapter(child: SizedBox(height: 10)),
        if (result.isNotEmpty)
          SliverPadding(
            padding: .symmetric(horizontal: 4),
            sliver: _resultWidget(),
          ),
      ],
    );
  }

  Widget _bookConfigLableWidget() {
    final isExists = allC.adultBook.isNotEmpty || allC.completedBook.isNotEmpty;
    return SliverToBoxAdapter(
      child: !isExists
          ? null
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                spacing: 10,
                crossAxisAlignment: .start,
                children: [
                  Text(
                    'Reader Config Files',
                    style: TextStyle(fontSize: 18, fontWeight: .w700),
                  ),
                  Row(
                    spacing: 10,
                    children: [
                      if (allC.adultBook.isNotEmpty)
                        FilledButton.tonalIcon(
                          onPressed: () {
                            context.push(
                              builder: (context) => SearchConfigResultPage(
                                title: 'Adult Books',
                                files: allC.toAdultBooks,
                              ),
                            );
                          },
                          label: Text('Adult Books : ${allC.adultBook.length}'),
                          icon: Icon(Icons.explicit_outlined),
                        ),
                      if (allC.completedBook.isNotEmpty)
                        FilledButton.tonalIcon(
                          onPressed: () {
                            context.push(
                              builder: (context) => SearchConfigResultPage(
                                title: 'Completed Books',
                                files: allC.toCompletedBooks,
                              ),
                            );
                          },
                          label: Text(
                            'Completed Books : ${allC.completedBook.length}',
                          ),
                          icon: Icon(Icons.check_circle_outline),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  SliverGrid _resultWidget() {
    return SliverGrid.builder(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: .68,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: result.length,
      itemBuilder: (context, index) => ReaderGridItem(
        file: result[index],
        onClicked: onClicked,
        onRightClicked: onRightClicked,
      ),
    );
  }

  SliverFillRemaining _emptyQueryWidget(String text) {
    return SliverFillRemaining(
      child: Center(
        child: Container(
          padding: .symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: col.surfaceContainer,
            borderRadius: .circular(15),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: .w700,
              fontSize: 18,
              color: col.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _searchWidget() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: .symmetric(vertical: 10, horizontal: 10),
        child: SearchBar(
          hintText: 'Search...',
          focusNode: focusNode,
          controller: searchController,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: .circular(15)),
          ),
          onChanged: onChanged,
          trailing: [
            IconButton(
              onPressed: () {
                focusNode.unfocus();
                searchController.text = '';
                result.clear();
                setState(() {
                  searching = false;
                });
              },
              icon: Icon(Icons.clear_all_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
