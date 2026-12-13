part 'chapter_content_replacer_number_matcher.dart';
part 'chapter_content_replacer_text_matcher.dart';

sealed class IChapterContentReplacerMatcher {
  const IChapterContentReplacerMatcher();
  String apply(String text);
  Map<String, dynamic> toJson();
  String get id;
  bool get enable;

  bool get isLineMatcher => this is ChapterContentReplacerLineMatcher;
  bool get isTexMatcher => this is ChapterContentReplacerTextMatcher;
}

extension IChapterContentReplacerListX on List<IChapterContentReplacerMatcher> {
  void sortUpLineMatcher() {
    sort((a, b) => a.isLineMatcher && !b.isLineMatcher ? -1 : 1);
  }

  void sortDownNegativeLineMatcher() {
    sort((a, b) {
      if (a.isLineMatcher && !b.isLineMatcher) {
        final mt = a as ChapterContentReplacerLineMatcher;
        return mt.start.isNegative || mt.line.isNegative ? 1 : -1;
      }
      return 1;
    });
  }
}
