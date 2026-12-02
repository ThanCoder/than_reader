import 'dart:convert';

import 'package:dart_core_extensions/dart_core_extensions.dart';
import 'package:dual_store/dual_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:t_server/t_server.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_chapter.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_desc.dart';
import 'package:than_reader/ui/components/t_text.dart';
import 'package:than_reader/ui/index.dart';

class NovelServerRequestPostList {
  final NovelChapter chapter;
  final bool success;
  final String message;

  const new({
    required this.chapter,
    required this.success,
    required this.message,
  });
}

class NovelServerHome extends StatefulWidget {
  const new({super.key, required this.novelStore, required this.desc});
  final DualStore novelStore;
  final NovelDesc desc;

  @override
  State<NovelServerHome> createState() => _NovelServerHomeState();
}

class _NovelServerHomeState extends State<NovelServerHome> {
  late final DualStore _store = widget.novelStore;
  late final DuBox<NovelDesc> descBox = _store.getBox<NovelDesc>();
  late final DuBox<NovelChapter> _chapterBox = _store.getBox();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startServer());
  }

  @override
  void dispose() {
    _server.stop();
    super.dispose();
  }

  final _server = TServer();
  final _router = THttpRouter();
  bool _postReqEnable = true;
  bool _deleteReqEnable = true;
  final List<NovelServerRequestPostList> _requstPostList = [];

  void _startServer() async {
    try {
      final doc = {
        '/api/chapters': 'chapters',
        '/api/langs': 'supported chapter langs',
        '/api/chapters-lang/:lang': 'filter langs',
        '/api/chapter-content/:id': 'chapter content',
        '/api/chapter': '`@post method` add chapter',
        '/api/chapter-delete/:id': '`@delete method` delete chapter',
      };
      _router.get('/', (ctx) async => ctx.response.json(doc));
      _router.get('/api', (ctx) async => ctx.response.json(doc));

      _router.get('/api/langs', (ctx) async {
        ctx.response.json({
          'success': true,
          'data': ChapterLaguage.values.map((e) => e.name).toList(),
        });
      });
      _router.get('/api/chapters', (ctx) async {
        final res = await _chapterBox.getAll();
        final mapList = res.map((e) => e.toApiJson()).toList();
        ctx.response.json({'success': true, 'data': mapList});
      });

      _router.get('/api/chapters-lang/:lang', (ctx) async {
        final lang = ctx.params['lang'];
        if (lang == null) {
          return await ctx.response.json({
            'success': false,
            'message': '`/api/chapters/[lang]` required',
          });
        }
        final res = await _chapterBox.find((e) => e.lang == .fromVal(lang));
        final mapList = res.map((e) => e.toApiJson()).toList();
        ctx.response.json({'success': true, 'data': mapList});
      });

      _router.get('/api/chapter-content/:id', (ctx) async {
        try {
          final idStr = ctx.params['id'];
          if (idStr == null) {
            return await ctx.response.json({
              'success': false,
              'message': '`/api/chapter-content/[id int]` required',
            });
          }
          final id = int.parse(idStr);
          final ch = await _chapterBox.getById(id);
          if (ch.isErr) {
            return await ctx.response.json({
              'success': false,
              'message': ch.unwrapError(),
            });
          }
          final content = await ch.unwrap().getContentOrNull<String>();
          return await ctx.response.json({'success': true, 'data': content});
        } catch (e) {
          return await ctx.response.json({
            'success': false,
            'message': '`/api/chapter-content/[id int]` required',
          });
        }
      });

      _router.post('/api/chapter', (ctx) async {
        if (!_postReqEnable) {
          return ctx.response.json({
            'success': false,
            'message': 'Post Request Denied!.{chapter:[1.0],title:[title],lang:[lang],content:[content],override=[def false]}',
          });
        }
        try {
          Map<String, dynamic> body = jsonDecode(await ctx.bodyText);
          final title = body.getString(['title'], def: 'Untitled');
          final chapter = body['chapter'] as double;
          final lang = ChapterLaguage.fromVal(body['lang']);
          final content = body['content'];
          final override = bool.tryParse(body['override']) ?? false;

          final newCh = NovelChapter(
            title: title,
            lang: lang,
            chapter: chapter,
            date: .now(),
          );

          // check old
          if (!override) {
            final findRes = await _chapterBox.findOne(
              (e) => e.chapter == chapter && e.lang == lang,
            );
            if (findRes != null) {
              return await ctx.response.json({
                'success': false,
                'message': 'chapter `$chapter` already exists',
              });
            }
          }

          final res = await _chapterBox.add(
            newCh,
            contentWriter: content == null
                ? NoneContentWriter()
                : TextCompressContentWriter(content),
          );
          if (res.isErr) {
            return await ctx.response.json({
              'success': false,
              'message': res.unwrapError(),
            });
          }

          _requstPostList.add(
            .new(chapter: newCh, success: true, message: 'Added'),
          );
          setState(() {});
          return await ctx.response.json({
            'success': true,
            'data': res.unwrap().toApiJson(),
            // 'data': newCh.toApiJson(),
          });
        } catch (e) {
          ctx.response.json({
            'success': false,
            'message':
                '${e.toString()}{chapter:[1.0],title:[default title],lang:[lang],content:[content],override=[def false]}',
          });
        }
      });

      _router.delete('/api/chapter-delete/:id', (ctx) async {
        if (!_deleteReqEnable) {
          return ctx.response.json({
            'success': false,
            'message': 'Delete Request Denied!',
          });
        }

        try {
          final idStr = ctx.params['id'];
          if (idStr == null) {
            return await ctx.response.json({
              'success': false,
              'message': '`/api/chapter-content/[id int]` required',
            });
          }
          final id = int.parse(idStr);
          final res = await _chapterBox.deleteById(id);

          if (res.isErr) {
            return await ctx.response.json({
              'success': false,
              'message':
                  '${res.unwrapError()} `/api/chapter-delete/[id int]` required',
            });
          }
          return await ctx.response.json({
            'success': true,
            'message': 'deleted',
          });
        } catch (e) {
          return await ctx.response.json({
            'success': false,
            'message': '`/api/chapter-delete/[id int]` required',
          });
        }
      });

      _server.setRouter(_router);
      await _server.start(port: 5000);
      if (!mounted) return;
      setState(() {});
    } catch (e) {
      showErrorDialog(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(title: Text('Novel Server')),
          SliverPadding(
            padding: .symmetric(vertical: 10, horizontal: 12),
            sliver: _headerList(),
          ),

          SliverList.builder(
            itemCount: _requstPostList.length,
            itemBuilder: (context, index) =>
                _postListItem(_requstPostList[index]),
          ),
        ],
      ),
    );
  }

  Widget _postListItem(NovelServerRequestPostList item) {
    return ExpansionTile(
      title: TText.heading('${item.chapter.chapter}-${item.chapter.title}'),
      children: [
        TText.heading('success: ${item.success}'),
        TText.small(item.message),
      ],
    );
  }

  SliverList _headerList() {
    return SliverList.list(
      children: [
        if (_server.isOpened)
          Center(
            child: TText.heading(
              'Server Running: `${_server.getAddress?.host}:${_server.port}`',
              props: .new(
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 18,
                  fontWeight: .bold,
                ),
              ),
            ),
          ),
        SizedBox(height: 12),
        SwitchListTile.adaptive(
          tileColor: context.colorScheme.surfaceContainer,
          shape: RoundedRectangleBorder(borderRadius: .circular(14)),
          title: TText.heading('Post Request'),
          subtitle: TText.small('Novel ထဲကို ထည့်သွင်းခြင်း Permission!'),
          value: _postReqEnable,
          onChanged: (value) {
            setState(() {
              _postReqEnable = value;
            });
          },
        ),
        SizedBox(height: 12),

        SwitchListTile.adaptive(
          tileColor: context.colorScheme.surfaceContainer,
          shape: RoundedRectangleBorder(borderRadius: .circular(14)),
          title: TText.heading('Delete Request'),
          subtitle: TText.small('Novel Delete Permission!'),
          value: _deleteReqEnable,
          onChanged: (value) {
            setState(() {
              _deleteReqEnable = value;
            });
          },
        ),
      ],
    );
  }
}
