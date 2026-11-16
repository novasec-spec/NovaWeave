import 'dart:convert';

import 'package:http/http.dart' as http;

class ResearchPaper {
  const ResearchPaper({
    required this.id,
    required this.title,
    required this.year,
    required this.authors,
    required this.venue,
    required this.citations,
    required this.doi,
    required this.abstractText,
  });

  final String id;
  final String title;
  final int? year;
  final List<String> authors;
  final String? venue;
  final int citations;
  final String? doi;
  final String abstractText;

  /// Parses one work from the OpenAlex `/works` response.
  factory ResearchPaper.fromOpenAlex(Map<String, dynamic> json) {
    final authors = <String>[];
    for (final entry in (json['authorships'] as List? ?? const []).take(3)) {
      final author = (entry as Map?)?['author'] as Map?;
      final name = author?['display_name'] as String?;
      if (name != null && name.isNotEmpty) authors.add(name);
    }
    final source = ((json['primary_location'] as Map?)?['source']) as Map?;
    return ResearchPaper(
      id: json['id'] as String? ?? '',
      title: json['display_name'] as String? ?? 'Untitled work',
      year: json['publication_year'] as int?,
      authors: authors,
      venue: source?['display_name'] as String?,
      citations: json['cited_by_count'] as int? ?? 0,
      doi: json['doi'] as String?,
      abstractText: invertedIndexToText(
        json['abstract_inverted_index'] as Map<String, dynamic>?,
      ),
    );
  }

  /// OpenAlex stores abstracts as {word: [positions]}. Rebuilds the sentence.
  static String invertedIndexToText(Map<String, dynamic>? index) {
    if (index == null || index.isEmpty) return '';
    final words = <int, String>{};
    index.forEach((word, positions) {
      for (final p in (positions as List).cast<int>()) {
        words[p] = word;
      }
    });
    final ordered = words.keys.toList()..sort();
    return ordered.map((p) => words[p]).join(' ');
  }
}

class ResearchException implements Exception {
  const ResearchException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Live literature search via the free, keyless OpenAlex API
/// (https://docs.openalex.org). No user data is sent with requests.
class ResearchService {
  ResearchService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _fields =
      'id,display_name,publication_year,doi,authorships,primary_location,'
      'cited_by_count,abstract_inverted_index';

  Future<List<ResearchPaper>> search(String query, {int perPage = 12}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final uri = Uri.https('api.openalex.org', '/works', {
      'search': trimmed,
      'per-page': '$perPage',
      'select': _fields,
    });

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const ResearchException(
        'Could not reach the research index. Check your connection and try again.',
      );
    }
    if (response.statusCode != 200) {
      throw ResearchException(
        'Research index returned HTTP ${response.statusCode}.',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (body['results'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    return results.map(ResearchPaper.fromOpenAlex).toList();
  }

  void dispose() => _client.close();
}
