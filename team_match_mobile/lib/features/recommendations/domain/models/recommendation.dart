import '../../../profile/domain/models/student_profile.dart';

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
  final StudentProfile? candidateProfile;
  final String? candidateAvailability;

  const Recommendation({
    required this.candidateId,
    required this.projectId,
    required this.criterionScores,
    required this.normalizedScores,
    required this.weightedContributions,
    required this.totalScore,
    required this.explanation,
    required this.generatedAt,
    this.candidateProfile,
    this.candidateAvailability,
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
      if (candidateAvailability != null) 'availability': candidateAvailability,
      if (candidateProfile != null) 'candidate_profile': candidateProfile!.toJson(),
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

    final rawAvail = (json['availability'] ??
            json['ketersediaan'] ??
            json['candidate_availability'])
        ?.toString();

    StudentProfile? candProfile;
    if (json['candidate_profile'] is Map<String, dynamic>) {
      candProfile = StudentProfile.fromJson(
        json['candidate_profile'] as Map<String, dynamic>,
      );
    } else if (json['name'] != null ||
        json['full_name'] != null ||
        json['nama'] != null ||
        json['skills'] != null) {
      candProfile = StudentProfile.fromApiJson(json);
    }

    return Recommendation(
      candidateId: json['candidate_id']?.toString() ?? '',
      projectId: json['project_id']?.toString() ?? '',
      criterionScores: critScores,
      normalizedScores: normScores,
      weightedContributions: weightedContribs,
      totalScore: total,
      explanation: json['explanation'] as String? ?? 'Rekomendasi SPK SAW',
      generatedAt: genAt,
      candidateProfile: candProfile,
      candidateAvailability: rawAvail,
    );
  }
}
