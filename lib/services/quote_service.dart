import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/quote_model.dart';

/// Fetches quotes from [api.quotable.io](https://api.quotable.io) first, then fallbacks
/// if the host is unreachable (DNS, outage, etc.).
class QuoteService {
  static const _headers = {
    'Accept': 'application/json',
    'User-Agent': 'Tido/1.0 (Flutter; https://github.com)',
  };

  static final _sources = <Uri>[
    Uri.parse('https://api.quotable.io/random'),
    Uri.parse('https://api.quotable.io/quotes/random?limit=1'),
    Uri.parse('https://dummyjson.com/quotes/random'),
    Uri.parse('https://zenquotes.io/api/random'),
  ];

  Future<QuoteModel> fetchQuote() async {
    Object? lastError;
    for (final uri in _sources) {
      try {
        final response = await http.get(uri, headers: _headers).timeout(
              const Duration(seconds: 15),
            );
        if (response.statusCode != 200) {
          lastError = Exception('HTTP ${response.statusCode} for $uri');
          continue;
        }
        final decoded = jsonDecode(response.body);
        final quote = _parseQuote(decoded);
        if (quote != null && quote.content.isNotEmpty) {
          return quote;
        }
      } catch (e) {
        lastError = e;
      }
    }
    throw Exception('Failed to load quote from all sources: $lastError');
  }

  static QuoteModel? _parseQuote(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final content = decoded['content'] as String? ??
          decoded['quote'] as String? ??
          decoded['q'] as String?;
      final author = decoded['author'] as String? ?? decoded['a'] as String?;
      if (content != null && author != null) {
        return QuoteModel(content: content.trim(), author: author.trim());
      }
      return null;
    }
    if (decoded is List && decoded.isNotEmpty) {
      final first = decoded.first;
      if (first is Map<String, dynamic>) {
        return _parseQuote(first);
      }
    }
    return null;
  }
}
