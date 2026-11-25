class Recommendation {
  final String candidateId;
  final String projectId;
  final Map<String, double> criterionScores; // Nilai kriteria mentah (x_ij)
  final Map<String, double> normalizedScores; // Nilai ternormalisasi (r_ij)
  final Map<String, double>
  weightedContributions; // Kontribusi terbobot (w_j * r_ij)
  final double totalScore; // Skor akhir preferensi (V_i)
  final String explanation; // Ringkasan penjelasan rekomendasi
  final DateTime generatedAt;

  const Recommendation({
    required this.candidateId,
    required this.projectId,
    required this.criterionScores,
    required this.normalizedScores,
    required this.weightedContributions,
    required this.totalScore,
    required this.explanation,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'candidate_id': candidateId,
      'project_id': projectId,
      'criterion_scores': criterionScores,
      'normalized_scores': normalizedScores,
      'weighted_contributions': weightedContributions,
      'total_score': totalScore,
      'explanation': explanation,
      'generated_at': generatedAt.toIso8601String(),
    };
  }

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    Map<String, double> parseMap(dynamic mapData) {
      if (mapData is! Map) return {};
      return Map<String, double>.from(
        mapData.map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      );
    }

    final critScores = parseMap(json['criterion_scores'] ?? json['raw_scores']);
    final normScores = parseMap(json['normalized_scores']);
    final weightedContribs = parseMap(
      json['weighted_contributions'] ?? json['criterion_contributions'],
    );
    final total = ((json['total_score'] ?? json['score'] ?? 0.0) as num)
        .toDouble();
    final dtStr = json['generated_at']?.toString();
    final genAt = dtStr != null
        ? (DateTime.tryParse(dtStr) ?? DateTime.now())
        : DateTime.now();

    return Recommendation(
      candidateId: json['candidate_id']?.toString() ?? '',
      projectId: json['project_id']?.toString() ?? '',
      criterionScores: critScores,
      normalizedScores: normScores,
      weightedContributions: weightedContribs,
      totalScore: total,
      explanation: json['explanation'] as String? ?? 'Rekomendasi SPK SAW',
      generatedAt: genAt,
    );
  }
}
