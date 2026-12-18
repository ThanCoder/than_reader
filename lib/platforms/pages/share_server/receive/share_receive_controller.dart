import 'dart:convert';

import 'package:t_client/t_client.dart';
import 'package:than_reader/core/controller/i_controller.dart';
import 'package:than_reader/platforms/pages/novel/models/novel_file.dart';
import 'package:than_reader/platforms/pages/share_server/receive/novel_database/share_novel_state.dart';

class ShareReceiveControllerNovelLoaded extends IControllerEvent {
  const new();
}

class ShareReceiveController extends IController {
  @override
  Future<void> init() async {}

  final _client = TClient();

  ShareNovelState novelState = .new();

  Future<void> fetchNovels(String host) async {
    try {
      novelState.isError = false;
      novelState.isLoading = true;
      addEvent(const ShareReceiveControllerNovelLoaded());
      final url = 'http://$host/api/novels';
      final apiRes = await _client.get(url);

      if (apiRes.isErr) {
        novelState.isError = true;
        novelState.isLoading = false;
        novelState.message = 'Api Url: $url\n${apiRes.unwrapError()}';
        addEvent(const ShareReceiveControllerNovelLoaded());
        return;
      }
      final apiInfo = apiRes.unwrap();
      if (apiInfo.statusCode != 200) {
        novelState.isError = true;
        novelState.message = 'Api statusCode : $url\n${apiInfo.statusCode}';
        addEvent(const ShareReceiveControllerNovelLoaded());
        return;
      }
      List<dynamic> jsonList = jsonDecode(apiInfo.body);
      // print(jsonList.first);
      novelState.list = jsonList.map((e) => NovelFile.fromJson(e)).toList();
      novelState.isLoading = false;
      addEvent(const ShareReceiveControllerNovelLoaded());
    } catch (e) {
      novelState.isError = true;
      novelState.isLoading = false;
      novelState.message = e.toString();
      addEvent(const ShareReceiveControllerNovelLoaded());
    }
  }
}
