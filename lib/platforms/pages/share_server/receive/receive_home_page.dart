import 'dart:convert';

import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:t_client/t_client.dart';
import 'package:than_reader/core/models/reader_file.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/receive_novel_list_section.dart';
import 'package:than_reader/platforms/pages/share_server/receive/reader_file/receive_reader_file_grid_list.dart';
import 'package:than_reader/platforms/pages/share_server/receive/receive_home_menu.dart';
import 'package:than_reader/platforms/pages/share_server/receive/share_receive_controller.dart';
import 'package:than_reader/ui/components/t_text.dart';
import 'package:than_reader/platforms/pages/share_server/receive/components/active_host_scanner_dialog.dart';
import 'package:than_reader/ui/index.dart';

String? _connectAddress;

class ReceiveHomePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ReceiveHomePage> createState() => _ReceiveHomePageState();
}

class _ReceiveHomePageState extends State<ReceiveHomePage> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((e) => init());
    super.initState();
  }

  @override
  void dispose() {
    client.close();
    controller.dispose();
    focusNode.dispose();
    _con.dispose();
    super.dispose();
  }

  final client = TClient();
  bool isLoading = false;
  final _con = ShareReceiveController();

  List<ReaderFile> files = [];
  List<ReaderFile> result = [];

  Future<void> init() async {
    try {
      _connectAddress ??= await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) => ActiveHostScannerDialog(),
      );
      if (_connectAddress == null) return;
      _con.fetchNovels(_connectAddress!);

      if (!mounted) return;
      setState(() {
        isLoading = true;
      });
      final url = 'http://$_connectAddress/api';
      final apiRes = await client.get(url);
      if (apiRes.isErr) {
        if (!mounted) return;
        setState(() {
          isLoading = false;
        });
        _connectAddress = null;
        showErrorDialog(context, 'Api Url: $url\n${apiRes.unwrapError()}');
        return;
      }
      final apiInfo = apiRes.unwrap();
      if (apiInfo.statusCode != 200) {
        if (!mounted) return;
        setState(() {
          isLoading = false;
        });
        showErrorDialog(
          context,
          'Api statusCode : $url\n${apiInfo.statusCode}',
        );
        return;
      }
      List<dynamic> jsonList = jsonDecode(apiInfo.body);
      files = jsonList.map((e) => ReaderFile.fromMap(e)).toList();

      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      showErrorDialog(context, e.toString());
    }
  }

  bool isSearch = false;
  final controller = TextEditingController();
  final focusNode = FocusNode();

  void onSearch(String val) {
    if (val.isEmpty) {
      if (!isSearch) return;
      isSearch = false;
      setState(() {});
      return;
    }
    result = files.where((e) => e.name.upper.contains(val.upper)).toList();
    isSearch = true;
    setState(() {});
  }

  void _showMenu() async {
    await ReceiveHomeMenu.show(
      context,
      props: .new(
        onCopyAddress: () async {
          if (_connectAddress == null) return;
          await Clipboard.setData(.new(text: _connectAddress!));
          if (!mounted) return;
          showSnackbar(context, '`$_connectAddress`: Copied');
        },
      ),
    );
  }

  ColorScheme get col => Theme.of(context).colorScheme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator.adaptive(
        onRefresh: init,
        child: CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            _appbar(),
            if (isLoading) SliverFillRemaining(child: Center(child: Loader())),
            if (!isLoading && _connectAddress == null)
              SliverFillRemaining(child: _adressNullWidget()),
            // search
            if (!isLoading && _connectAddress != null)
              SliverToBoxAdapter(child: _search()),
            // body
            if (!isLoading && _connectAddress != null && !isSearch)
              SliverPadding(
                padding: .symmetric(vertical: 10, horizontal: 15),
                sliver: ReceiveNovelListSection(
                  connectAddress: _connectAddress!,
                  controller: _con,
                ),
              ),

            if (!isLoading && _connectAddress != null)
              SliverPadding(
                padding: .symmetric(vertical: 10, horizontal: 15),
                sliver: _body,
              ),
          ],
        ),
      ),
    );
  }

  SliverAppBar _appbar() {
    return SliverAppBar(
      snap: true,
      floating: true,
      pinned: false,
      title: TText.heading('Receive'),
      actions: [
        if (TPlatform.isDesktop && !isLoading)
          IconButton(onPressed: init, icon: Icon(Icons.refresh_outlined)),

        IconButton(onPressed: _showMenu, icon: Icon(Icons.more_vert_outlined)),
      ],
    );
  }

  Padding _search() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SearchBar(
        controller: controller,
        focusNode: focusNode,
        hintText: 'Search....',
        onChanged: onSearch,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: .circular(15)),
        ),
        trailing: [
          IconButton(
            onPressed: () {
              controller.text = '';
              focusNode.unfocus();
              isSearch = false;
              setState(() {});
            },
            icon: Icon(Icons.clear_all_outlined),
          ),
        ],
      ),
    );
  }

  Center _adressNullWidget() {
    return Center(
      child: Container(
        padding: .symmetric(vertical: 10, horizontal: 15),
        decoration: BoxDecoration(
          color: col.surfaceContainer,
          borderRadius: .circular(15),
          border: .all(color: col.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: .center,
          mainAxisSize: .min,
          children: [
            Text('Rescan', style: TextStyle(fontSize: 20, fontWeight: .w700)),
            SizedBox(height: 10),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: col.primary,
                foregroundColor: col.onPrimary,
              ),
              onPressed: init,
              icon: Icon(Icons.repeat),
            ),
          ],
        ),
      ),
    );
  }

  Widget get _body {
    var list = files;
    if (isSearch) {
      list = result;
    }
    return ReceiveReaderFileGridList(
      list: list,
      connectAddress: _connectAddress,
    );
  }
}
