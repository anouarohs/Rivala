class MatchCommentary {
  factory MatchCommentary.fromJson(Map<String, dynamic> json) {
    return MatchCommentary(
      minute: json['minute'] as int? ?? 0,
      text: json['text'] as String? ?? '',
      isCritical: json['is_critical'] as bool? ?? false,
    );
  }
  const MatchCommentary({
    required this.minute,
    required this.text,
    this.isCritical = false,
  });

  final int minute;
  final String text;
  final bool isCritical;

  Map<String, dynamic> toJson() => {
        'minute': minute,
        'text': text,
        'is_critical': isCritical,
      };
}

