import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/translationService.dart';

// ─────────────────────────────────────────────────────────────────
//  Translator State
// ─────────────────────────────────────────────────────────────────

enum TranslationStatus { idle, loading, success, error }

class TranslatorState {
  const TranslatorState({
    this.sourceText = '',
    this.translatedText = '',
    this.sourceLang = 'auto',
    this.targetLang = 'en',
    this.status = TranslationStatus.idle,
    this.errorMessage,
  });

  final String sourceText;
  final String translatedText;
  final String sourceLang;
  final String targetLang;
  final TranslationStatus status;
  final String? errorMessage;

  bool get isLoading => status == TranslationStatus.loading;
  bool get hasResult => status == TranslationStatus.success && translatedText.isNotEmpty;
  bool get hasError => status == TranslationStatus.error;
  bool get isSwappable => sourceLang != 'auto';

  TranslatorState copyWith({
    String? sourceText,
    String? translatedText,
    String? sourceLang,
    String? targetLang,
    TranslationStatus? status,
    String? errorMessage,
  }) {
    return TranslatorState(
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      sourceLang: sourceLang ?? this.sourceLang,
      targetLang: targetLang ?? this.targetLang,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  Translator Notifier
// ─────────────────────────────────────────────────────────────────

class TranslatorNotifier extends Notifier<TranslatorState> {
  @override
  TranslatorState build() => const TranslatorState();

  final TranslationService _service = TranslationService.instance;

  // ─────────────────────────────────────────────────────────────

  /// Triggers translation of [text] using the Antigravity API.
  Future<void> translate(String text) async {
    if (text.trim().isEmpty) return;

    state = state.copyWith(
      sourceText: text,
      status: TranslationStatus.loading,
      translatedText: '',
      errorMessage: null,
    );

    try {
      final result = await _service.translateText(
        text,
        from: state.sourceLang,
        to: state.targetLang,
      );

      state = state.copyWith(
        translatedText: result,
        status: TranslationStatus.success,
      );
    } on TranslationException catch (e) {
      state = state.copyWith(
        status: TranslationStatus.error,
        errorMessage: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        status: TranslationStatus.error,
        errorMessage: 'An unexpected error occurred.',
      );
    }
  }

  /// Clears both source and translation text.
  void clearAll() {
    state = const TranslatorState(
      sourceLang: 'auto',
      targetLang: 'en',
    );
  }

  /// Clears only the source text input.
  void clearInput() {
    state = state.copyWith(
      sourceText: '',
      translatedText: '',
      status: TranslationStatus.idle,
    );
  }

  /// Sets the source language.
  void setSourceLang(String langCode) {
    state = state.copyWith(sourceLang: langCode);
  }

  /// Sets the target language.
  void setTargetLang(String langCode) {
    state = state.copyWith(targetLang: langCode);
  }

  /// Swaps source ↔ target languages (and their text if translated).
  void swapLanguages() {
    if (!state.isSwappable) return; // can't swap if source is "auto"

    state = state.copyWith(
      sourceLang: state.targetLang,
      targetLang: state.sourceLang,
      sourceText: state.translatedText.isNotEmpty ? state.translatedText : state.sourceText,
      translatedText: '',
      status: TranslationStatus.idle,
    );
  }
}

// ─── Provider ────────────────────────────────────────────────────

final translatorProvider = NotifierProvider<TranslatorNotifier, TranslatorState>(
  TranslatorNotifier.new,
);
