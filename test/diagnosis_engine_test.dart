import 'package:flutter_test/flutter_test.dart';
import 'package:nova_weave/features/crop_protection/diagnosis_engine.dart';
import 'package:nova_weave/features/crop_protection/knowledge_base.dart';

void main() {
  group('diagnose', () {
    test('returns nothing when no symptoms are observed', () {
      expect(diagnose(crop: 'Tomato', observed: {}), isEmpty);
    });

    test(
      'ranks early blight first for classic target-spot symptoms on tomato',
      () {
        final results = diagnose(
          crop: 'Tomato',
          observed: {'leaf_spots', 'concentric_rings', 'yellow_halo'},
        );
        expect(results, isNotEmpty);
        expect(results.first.threat.id, 'early_blight');
        expect(results.first.confidence, MatchConfidence.strong);
      },
    );

    test('only returns threats that affect the selected crop', () {
      final results = diagnose(
        crop: 'Maize',
        observed: {'leaf_holes', 'frass'},
      );
      expect(results.map((r) => r.threat.id), ['fall_armyworm']);
    });

    test('scores stay within 0..1 and are sorted descending', () {
      final results = diagnose(
        crop: 'Potato',
        observed: {
          'water_soaked',
          'leaf_spots',
          'fruit_rot',
          'insects_visible',
        },
      );
      for (final r in results) {
        expect(r.score, inInclusiveRange(0, 1));
      }
      for (var i = 1; i < results.length; i++) {
        expect(results[i - 1].score, greaterThanOrEqualTo(results[i].score));
      }
    });

    test('reports symptoms that are missing from the observation', () {
      final results = diagnose(crop: 'Tomato', observed: {'webbing'});
      final mites = results.firstWhere((r) => r.threat.id == 'spider_mites');
      expect(mites.matched, {'webbing'});
      expect(mites.missing, containsAll(['stippling', 'yellowing']));
    });

    test('respects the result limit', () {
      final results = diagnose(
        crop: 'Tomato',
        observed: {
          'leaf_spots',
          'insects_visible',
          'webbing',
          'sticky_residue',
        },
        limit: 1,
      );
      expect(results, hasLength(1));
    });

    test('every knowledge-base symptom has a label', () {
      for (final threat in threatKnowledge) {
        for (final symptom in threat.symptoms) {
          expect(
            symptomLabels.containsKey(symptom),
            isTrue,
            reason: '${threat.id} uses unknown symptom $symptom',
          );
        }
      }
    });
  });
}
