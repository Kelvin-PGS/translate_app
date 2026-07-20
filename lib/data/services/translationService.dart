import 'dart:convert';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────────
//  Custom Exception
// ─────────────────────────────────────────────────────────────────

class TranslationException implements Exception {
  const TranslationException(this.message);
  final String message;

  @override
  String toString() => 'TranslationException: $message';
}

// ─────────────────────────────────────────────────────────────────
//  Translation Service — MyMemory API (fixed parsing)
// ─────────────────────────────────────────────────────────────────

class TranslationService {
  TranslationService._();
  static final TranslationService instance = TranslationService._();

  static const String _baseUrl = 'https://api.mymemory.translated.net/get';

  static const Map<String, String> _langCodeMap = {
    'auto': 'id',
    'id':   'id',
    'en':   'en',
    'fr':   'fr',
    'de':   'de',
    'es':   'es', 
    'ja':   'ja',
    'zh':   'zh',
    'ar':   'ar',
    'ko':   'ko',
    'ru':   'ru',
    'pt':   'pt',
    'it':   'it',
    'nl':   'nl',
    'tr':   'tr',
    'hi':   'hi',
  };

  /// Translates [text] from [from] language to [to] language.
  Future<String> translateText(
    String text, {
    String from = 'id',
    String to   = 'en',
  }) async {
    if (text.trim().isEmpty) {
      throw const TranslationException('Text cannot be empty.');
    }

    final sourceLang = _langCodeMap[from] ?? 'id';
    final targetLang = _langCodeMap[to]   ?? 'en';

    // MyMemory requires: id-ID|en-US format for better accuracy
    final langPair = '${sourceLang}-${sourceLang.toUpperCase()}|${targetLang}-${targetLang.toUpperCase()}';

    final uri = Uri.parse(
      '$_baseUrl?q=${Uri.encodeComponent(text.trim())}&langpair=$langPair',
    );

    try {
      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        // 1. First try: pick best match from 'matches' array
        //    where translation != original text (skip untranslated entries)
        final matches = data['matches'] as List<dynamic>?;
        if (matches != null && matches.isNotEmpty) {
          // Sort by quality descending, pick first where translation differs
          final validMatches = matches
              .cast<Map<String, dynamic>>()
              .where((m) {
                final seg   = (m['segment']     ?? '').toString().toLowerCase().trim();
                final trans = (m['translation'] ?? '').toString().toLowerCase().trim();
                return trans.isNotEmpty && trans != seg;
              })
              .toList()
            ..sort((a, b) {
              final qa = double.tryParse(a['quality'].toString()) ?? 0;
              final qb = double.tryParse(b['quality'].toString()) ?? 0;
              return qb.compareTo(qa);
            });

          if (validMatches.isNotEmpty) {
            return validMatches.first['translation'].toString().trim();
          }
        }

        // 2. Fallback: use responseData.translatedText if it differs
        final responseData = data['responseData'] as Map<String, dynamic>?;
        final translated = responseData?['translatedText']?.toString().trim() ?? '';
        if (translated.isNotEmpty &&
            translated.toLowerCase() != text.trim().toLowerCase()) {
          return translated;
        }

        throw const TranslationException(
          'No translation found. Try a different word or language pair.',
        );
      } else {
        throw TranslationException('HTTP ${response.statusCode}');
      }
    } on TranslationException {
      rethrow;
    } catch (e) {
      throw TranslationException('Network error: $e');
    }
  }
}