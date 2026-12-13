part of 'chapter_content_replacer.dart';

class ChapterContentReplacerLineMatcher extends IChapterContentReplacerMatcher {
  @override
  final String id;
  @override
  final bool enable;
  final int start;
  final int line;
  final String toText;

  const ChapterContentReplacerLineMatcher({
    required this.id,
    required this.start,
    required this.line,
    required this.toText,
    required this.enable,
  });

  @override
  String apply(String text) {
    final lines = text.split('\n');

    final normalizedStart = start < 0 ? lines.length + start : start;

    final normalizedEnd = line == -1 ? lines.length : normalizedStart + line;

    if (line < -1 ||
        normalizedStart < 0 ||
        normalizedStart > lines.length ||
        normalizedEnd > lines.length ||
        normalizedEnd < normalizedStart) {
      return text;
    }

    lines.replaceRange(normalizedStart, normalizedEnd, [toText]);

    return lines.join('\n');
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'enable': enable,
      'start': start,
      'line': line,
      'toText': toText,
    };
  }

  factory ChapterContentReplacerLineMatcher.fromJson(
    Map<String, dynamic> json,
  ) {
    return ChapterContentReplacerLineMatcher(
      id: json['id'],
      enable: json['enable'] ?? false,
      start: json['start'],
      line: json['line'],
      toText: json['toText'],
    );
  }

  @override
  String toString() {
    return '''ChapterContentReplacerLineMatcher(id: $id, enable: $enable, start: $start, line: $line, toText: $toText)''';
  }

  ChapterContentReplacerLineMatcher copyWith({
    String? id,
    bool? enable,
    int? start,
    int? line,
    String? toText,
  }) {
    return ChapterContentReplacerLineMatcher(
      id: id ?? this.id,
      enable: enable ?? this.enable,
      start: start ?? this.start,
      line: line ?? this.line,
      toText: toText ?? this.toText,
    );
  }
}
