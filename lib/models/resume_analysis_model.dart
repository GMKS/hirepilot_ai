class ResumeAnalysisModel {
  const ResumeAnalysisModel({
    required this.matchScore,
    required this.recommendation,
    required this.strengths,
    required this.weaknesses,
  });

  final int matchScore;
  final String recommendation;
  final List<String> strengths;
  final List<String> weaknesses;

  Map<String, dynamic> toMap() {
    return {
      'match_score': matchScore,
      'recommendation': recommendation,
      'strengths': strengths,
      'weaknesses': weaknesses,
    };
  }

  factory ResumeAnalysisModel.fromMap(Map<String, dynamic> map) {
    return ResumeAnalysisModel(
      matchScore: (map['match_score'] as num?)?.toInt() ?? 0,
      recommendation: map['recommendation']?.toString() ?? 'Pending',
      strengths: (map['strengths'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      weaknesses: (map['weaknesses'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}
