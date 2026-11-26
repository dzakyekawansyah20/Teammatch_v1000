import '../../../projects/domain/models/project.dart';

/// Model penampung hasil kalkulasi rekomendasi proyek untuk profil mahasiswa
/// menggunakan metode Simple Additive Weighting (SAW).
class ProjectRecommendation {
  final Project project;
  final double score; // Nilai preferensi V_i dalam rentang [0.0, 1.0]
  final Map<String, double> criterionScores; // Nilai mentah (x_ij)
  final Map<String, double> normalizedScores; // Nilai ternormalisasi (r_ij)
  final Map<String, double>
  weightedContributions; // Kontribusi terbobot (W_j * r_ij)
  final String matchReason; // Penjelasan ringkas kecocokan
  final List<String> matchedSkills; // Irisan keahlian mahasiswa dan proyek

  const ProjectRecommendation({
    required this.project,
    required this.score,
    required this.criterionScores,
    required this.normalizedScores,
    required this.weightedContributions,
    required this.matchReason,
    required this.matchedSkills,
  });

  /// Persentase kecocokan dalam rentang [0, 100]
  int get matchPercentage => (score * 100).round().clamp(0, 100);

  Map<String, dynamic> toJson() {
    return {
      'project_id': project.id,
      'score': score,
      'match_percentage': matchPercentage,
      'criterion_scores': criterionScores,
      'normalized_scores': normalizedScores,
      'weighted_contributions': weightedContributions,
      'match_reason': matchReason,
      'matched_skills': matchedSkills,
    };
  }

  factory ProjectRecommendation.fromApiJson(Map<String, dynamic> json) {
    final Map<String, dynamic> projectMap = (json['project'] is Map)
        ? Map<String, dynamic>.from(json['project'] as Map)
        : json;

    final project = Project.fromApiJson(projectMap);
    final score = double.tryParse(json['score']?.toString() ?? '0.0') ?? 0.0;

    final rawScores = json['raw_values'] ?? json['criterion_scores'];
    final Map<String, double> criterionScores = {};
    if (rawScores is Map) {
      rawScores.forEach((k, v) {
        criterionScores[k.toString()] =
            double.tryParse(v?.toString() ?? '0.0') ?? 0.0;
      });
    }

    final normScores = json['normalized_values'] ?? json['normalized_scores'];
    final Map<String, double> normalizedScores = {};
    if (normScores is Map) {
      normScores.forEach((k, v) {
        normalizedScores[k.toString()] =
            double.tryParse(v?.toString() ?? '0.0') ?? 0.0;
      });
    }

    final weighted = json['weighted_contributions'];
    final Map<String, double> weightedContributions = {};
    if (weighted is Map) {
      weighted.forEach((k, v) {
        weightedContributions[k.toString()] =
            double.tryParse(v?.toString() ?? '0.0') ?? 0.0;
      });
    }

    List<String> matchedSkills = [];
    if (json['matched_skills'] is List) {
      matchedSkills = (json['matched_skills'] as List)
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final matchReason = json['match_reason']?.toString() ?? '';

    return ProjectRecommendation(
      project: project,
      score: score,
      criterionScores: criterionScores,
      normalizedScores: normalizedScores,
      weightedContributions: weightedContributions,
      matchReason: matchReason,
      matchedSkills: matchedSkills,
    );
  }
}
