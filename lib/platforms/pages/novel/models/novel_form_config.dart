class NovelFormConfig {
  final Set<String> replaceMatcherId;

  const new({required this.replaceMatcherId});

  NovelFormConfig copyWith({Set<String>? replaceMatcherId}) {
    return NovelFormConfig(
      replaceMatcherId: replaceMatcherId ?? this.replaceMatcherId,
    );
  }

  Map<String, dynamic> toJson() {
    return {'replaceMatcherId': replaceMatcherId.toList()};
  }

  factory NovelFormConfig.fromJson(Map<String, dynamic> json) {
    return NovelFormConfig(
      replaceMatcherId: Set<String>.from(json['replaceMatcherId'] ?? []),
    );
  }

  factory NovelFormConfig.empty() {
    return NovelFormConfig(replaceMatcherId: const {});
  }
}
