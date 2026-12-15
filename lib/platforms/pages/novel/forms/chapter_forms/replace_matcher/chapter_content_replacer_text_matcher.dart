part of 'chapter_content_replacer.dart';

class ChapterContentReplacerTextMatcher extends IChapterContentReplacerMatcher {
  @override
  final String id;
  final String matchText;
  final String toText;

  const new({required this.id, required this.matchText, required this.toText});

  @override
  String apply(String text) {
    try {
      return text.replaceAll(RegExp(matchText, multiLine: true), toText).trim();
    } on FormatException {
      return text;
    }
  }

  @override
  Map<String, dynamic> toJson() {
    return {'id': id, 'matchText': matchText, 'toText': toText};
  }

  factory ChapterContentReplacerTextMatcher.fromJson(
    Map<String, dynamic> json,
  ) {
    return ChapterContentReplacerTextMatcher(
      id: json['id'],
      matchText: json['matchText'],
      toText: json['toText'],
    );
  }

  ChapterContentReplacerTextMatcher copyWith({
    String? id,
    String? matchText,
    String? toText,
  }) {
    return ChapterContentReplacerTextMatcher(
      id: id ?? this.id,
      matchText: matchText ?? this.matchText,
      toText: toText ?? this.toText,
    );
  }

  @override
  String toString() {
    return '''ChapterContentReplacerTextMatcher(id: $id, matchText: $matchText, toText: $toText)''';
  }
}
