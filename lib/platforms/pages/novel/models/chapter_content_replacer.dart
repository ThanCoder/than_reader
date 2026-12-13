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
  /// Line matcher တွေကို အပေါ်ပိုင်း (အစ) မှာ ထားမယ်
  void sortUpLineMatcher() {
    sort((a, b) {
      if (a.isLineMatcher && b.isTexMatcher) {
        return -1;
      }
      if (a.isTexMatcher && b.isLineMatcher) {
        return 1;
      }
      if (a.isLineMatcher && b.isLineMatcher) {
        final mc = a as ChapterContentReplacerLineMatcher;
        return mc.start.isNegative || mc.line.isNegative ? 1 : -1;
      }

      return 0;
    });
  }
}
