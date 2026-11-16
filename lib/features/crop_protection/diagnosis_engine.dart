import 'knowledge_base.dart';

/// How well a threat explains the observed symptoms.
enum MatchConfidence { strong, possible, weak }

class DiagnosisResult {
  const DiagnosisResult({
    required this.threat,
    required this.score,
    required this.matched,
    required this.missing,
  });

  final CropThreat threat;

  /// 0..1 blend of recall (how much of the threat's profile was seen) and
  /// precision (how much of what was observed the threat explains).
  final double score;
  final Set<String> matched;

  /// Symptoms that are typical of the threat but were not reported.
  final Set<String> missing;

  MatchConfidence get confidence {
    if (score >= 0.6) return MatchConfidence.strong;
    if (score >= 0.35) return MatchConfidence.possible;
    return MatchConfidence.weak;
  }
}

/// Transparent rule-based diagnosis: no black box, every score is explainable.
///
/// Score = 0.6 * recall + 0.4 * precision, where
///   recall    = matched / threat.symptoms.length
///   precision = matched / observed.length
List<DiagnosisResult> diagnose({
  required String crop,
  required Set<String> observed,
  List<CropThreat> knowledge = threatKnowledge,
  int limit = 3,
}) {
  if (observed.isEmpty) return const [];

  final results = <DiagnosisResult>[];
  for (final threat in knowledge) {
    if (!threat.crops.contains(crop)) continue;

    final matched = observed.intersection(threat.symptoms);
    if (matched.isEmpty) continue;

    final recall = matched.length / threat.symptoms.length;
    final precision = matched.length / observed.length;
    results.add(
      DiagnosisResult(
        threat: threat,
        score: 0.6 * recall + 0.4 * precision,
        matched: matched,
        missing: threat.symptoms.difference(observed),
      ),
    );
  }

  results.sort((a, b) => b.score.compareTo(a.score));
  return results.take(limit).toList();
}
