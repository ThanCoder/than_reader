import 'package:than_reader/core/controller/i_controller.dart';

class NovelDescControllerJumpLastMark extends IControllerEvent {
  const new();
}

class NovelDescControllerHasJumpLastMark extends IControllerEvent {
  const new();
}

class NovelDescController extends IController {
  @override
  Future<void> init() async {}

  NovelChapterSliverListState novelChapterSliverListState = .new();
  double headerHeight = 550;

  void jumpLastMark() {
    addEvent(const NovelDescControllerJumpLastMark());
  }
}

class NovelChapterSliverListState {
  bool hasLastMark = false;
  int scrollToItemPos = -1;
  double itemHeight = 90;
  double separatorHeight = 10;
}
