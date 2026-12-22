class CatFact {
  final String fact;
  final int length;

  const CatFact({
    required this.fact,
    required this.length,
  });

  factory CatFact.fromJson(Map<String, dynamic> json) {
    return CatFact(
      fact: json['fact']?.toString() ?? '',
      length: (json['length'] as num?)?.toInt() ?? 0,
    );
  }
}
