class AnalysisRequest {
  final String code;

  AnalysisRequest({required this.code});

  Map<String, dynamic> toJson() => {
        'code': code,
      };
}

class AnalysisResponse {
  final int bugs;
  final int complexity;
  final int performance;
  final int security;
  final List<String> suggestions;
  final String optimizedCode;

  AnalysisResponse({
    required this.bugs,
    required this.complexity,
    required this.performance,
    required this.security,
    required this.suggestions,
    required this.optimizedCode,
  });

  factory AnalysisResponse.fromJson(Map<String, dynamic> json) {
    return AnalysisResponse(
      bugs: json['bugs'] as int? ?? 0,
      complexity: json['complexity'] as int? ?? 0,
      performance: json['performance'] as int? ?? 0,
      security: json['security'] as int? ?? 0,
      suggestions: List<String>.from(json['suggestions'] as List? ?? []),
      optimizedCode: json['optimizedCode'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'bugs': bugs,
        'complexity': complexity,
        'performance': performance,
        'security': security,
        'suggestions': suggestions,
        'optimizedCode': optimizedCode,
      };
}
