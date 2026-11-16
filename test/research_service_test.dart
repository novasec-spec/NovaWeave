import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nova_weave/features/research/research_service.dart';

void main() {
  group('ResearchPaper.invertedIndexToText', () {
    test('rebuilds sentence order from word positions', () {
      final text = ResearchPaper.invertedIndexToText({
        'Maize': [0],
        'yield': [2],
        'improves': [1],
        'under': [3],
        'drought': [4],
      });
      expect(text, 'Maize improves yield under drought');
    });

    test('returns empty string for missing abstracts', () {
      expect(ResearchPaper.invertedIndexToText(null), '');
      expect(ResearchPaper.invertedIndexToText({}), '');
    });
  });

  group('ResearchService.search', () {
    test('parses OpenAlex works into papers', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.openalex.org');
        expect(request.url.queryParameters['search'], 'fall armyworm');
        return http.Response(
          jsonEncode({
            'results': [
              {
                'id': 'https://openalex.org/W1',
                'display_name': 'Sample title',
                'publication_year': 2021,
                'doi': 'https://doi.org/10.1000/xyz',
                'cited_by_count': 42,
                'authorships': [
                  {
                    'author': {'display_name': 'A. Author'},
                  },
                  {
                    'author': {'display_name': 'B. Author'},
                  },
                ],
                'primary_location': {
                  'source': {'display_name': 'Journal X'},
                },
                'abstract_inverted_index': {
                  'Pests': [0],
                  'matter': [1],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = ResearchService(client: client);
      final papers = await service.search('fall armyworm');

      expect(papers, hasLength(1));
      final p = papers.single;
      expect(p.title, 'Sample title');
      expect(p.year, 2021);
      expect(p.authors, ['A. Author', 'B. Author']);
      expect(p.venue, 'Journal X');
      expect(p.citations, 42);
      expect(p.abstractText, 'Pests matter');
    });

    test('throws a friendly error on HTTP failure', () async {
      final client = MockClient((_) async => http.Response('nope', 503));
      final service = ResearchService(client: client);
      expect(() => service.search('maize'), throwsA(isA<ResearchException>()));
    });

    test(
      'returns no results for a blank query without a network call',
      () async {
        var called = false;
        final client = MockClient((_) async {
          called = true;
          return http.Response('{}', 200);
        });
        final papers = await ResearchService(client: client).search('   ');
        expect(papers, isEmpty);
        expect(called, isFalse);
      },
    );
  });
}
