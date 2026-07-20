import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../providers/translator_provider.dart';

/// The main translator card on the Home screen.
/// Contains: language selectors, source input, translate button, result card.
class TranslatorCard extends ConsumerStatefulWidget {
  const TranslatorCard({super.key});

  @override
  ConsumerState<TranslatorCard> createState() => _TranslatorCardState();
}

class _TranslatorCardState extends ConsumerState<TranslatorCard> {
  final _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _handleTranslate() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    ref.read(translatorProvider.notifier).translate(text);
  }

  void _handleClear() {
    _inputController.clear();
    ref.read(translatorProvider.notifier).clearInput();
  }

  Future<void> _handleCopy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.copiedToClipboard),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(translatorProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 24,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Language Selector Row ─────────────────────────────
          _LanguageSelectorRow(
            sourceLang: state.sourceLang,
            targetLang: state.targetLang,
            canSwap: state.isSwappable,
            onSourceChanged: (code) =>
                ref.read(translatorProvider.notifier).setSourceLang(code),
            onTargetChanged: (code) =>
                ref.read(translatorProvider.notifier).setTargetLang(code),
            onSwap: () => ref.read(translatorProvider.notifier).swapLanguages(),
          ),

          const Divider(height: 1),

          // ── Source Text Input ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _inputController,
                  maxLines: 4,
                  minLines: 3,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: AppStrings.enterTextToTranslate,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Clear button
                    if (_inputController.text.isNotEmpty)
                      _IconActionButton(
                        icon: Icons.clear_rounded,
                        label: AppStrings.clear,
                        onTap: _handleClear,
                        color: AppColors.textSecondary,
                      ),
                    const SizedBox(width: 8),
                    // Copy source
                    if (_inputController.text.isNotEmpty)
                      _IconActionButton(
                        icon: Icons.copy_rounded,
                        label: AppStrings.copy,
                        onTap: () => _handleCopy(_inputController.text),
                        color: AppColors.textSecondary,
                      ),
                  ],
                ),
              ],
            ),
          ),

          // ── Translate Button ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: _TranslateButton(
                isLoading: state.isLoading,
                onPressed: _handleTranslate,
              ),
            ),
          ),

          // ── Result Card ───────────────────────────────────────
          if (state.hasResult || state.hasError || state.isLoading)
            _TranslationResult(
              state: state,
              onCopy: () => _handleCopy(state.translatedText),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─── Language Selector Row ────────────────────────────────────────

class _LanguageSelectorRow extends StatelessWidget {
  const _LanguageSelectorRow({
    required this.sourceLang,
    required this.targetLang,
    required this.canSwap,
    required this.onSourceChanged,
    required this.onTargetChanged,
    required this.onSwap,
  });

  final String sourceLang;
  final String targetLang;
  final bool canSwap;
  final void Function(String) onSourceChanged;
  final void Function(String) onTargetChanged;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: _LanguageDropdown(
              selectedCode: sourceLang,
              onChanged: onSourceChanged,
              hint: AppStrings.sourceLanguage,
            ),
          ),

          // Swap Button
          GestureDetector(
            onTap: canSwap ? onSwap : null,
            child: AnimatedOpacity(
              opacity: canSwap ? 1.0 : 0.3,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                  ),
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
            ),
          ),

          Expanded(
            child: _LanguageDropdown(
              selectedCode: targetLang,
              onChanged: onTargetChanged,
              hint: AppStrings.targetLanguage,
              excludeAuto: true,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Language Dropdown ────────────────────────────────────────────

class _LanguageDropdown extends StatelessWidget {
  const _LanguageDropdown({
    required this.selectedCode,
    required this.onChanged,
    required this.hint,
    this.excludeAuto = false,
  });

  final String selectedCode;
  final void Function(String) onChanged;
  final String hint;
  final bool excludeAuto;

  @override
  Widget build(BuildContext context) {
    final languages = AppStrings.languages
        .where((l) => excludeAuto ? l['code'] != 'auto' : true)
        .toList();

    final selected = languages.firstWhere(
      (l) => l['code'] == selectedCode,
      orElse: () => languages.first,
    );

    return GestureDetector(
      onTap: () => _showLanguagePicker(context, languages),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.bgInputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              selected['flag'] ?? '🌐',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                selected['name'] ?? hint,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(
    BuildContext context,
    List<Map<String, String>> languages,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select Language',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: languages.length,
                  itemBuilder: (ctx, i) {
                    final lang = languages[i];
                    final isSelected = lang['code'] == selectedCode;
                    return ListTile(
                      leading: Text(
                        lang['flag'] ?? '🌐',
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        lang['name'] ?? '',
                        style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_rounded,
                              color: AppColors.primary)
                          : null,
                      onTap: () {
                        onChanged(lang['code']!);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Translate Button ─────────────────────────────────────────────

class _TranslateButton extends StatelessWidget {
  const _TranslateButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: isLoading
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        AppStrings.translating,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.translate,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ─── Translation Result Card ──────────────────────────────────────

class _TranslationResult extends StatelessWidget {
  const _TranslationResult({required this.state, required this.onCopy});

  final TranslatorState state;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: state.hasError
            ? AppColors.errorRed.withOpacity(0.08)
            : AppColors.bgInputFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: state.hasError
              ? AppColors.errorRed.withOpacity(0.3)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                state.hasError
                    ? Icons.error_outline_rounded
                    : Icons.translate_rounded,
                size: 14,
                color: state.hasError
                    ? AppColors.errorRed
                    : AppColors.accent,
              ),
              const SizedBox(width: 6),
              Text(
                state.hasError
                    ? 'Error'
                    : AppStrings.translationResult,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  color: state.hasError
                      ? AppColors.errorRed
                      : AppColors.accent,
                ),
              ),
              const Spacer(),
              if (state.hasResult)
                GestureDetector(
                  onTap: onCopy,
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (state.isLoading)
            const _ShimmerLoading()
          else
            Text(
              state.hasError
                  ? state.errorMessage ?? AppStrings.translateError
                  : state.translatedText,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: state.hasError
                    ? AppColors.errorRed
                    : AppColors.textPrimary,
                height: 1.6,
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Shimmer Loading Placeholder ─────────────────────────────────

class _ShimmerLoading extends StatelessWidget {
  const _ShimmerLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ShimmerLine(width: double.infinity)
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1.2.seconds),
        const SizedBox(height: 8),
        _ShimmerLine(width: 200)
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1.2.seconds, delay: 200.ms),
        const SizedBox(height: 8),
        _ShimmerLine(width: 140)
            .animate(onPlay: (c) => c.repeat())
            .shimmer(duration: 1.2.seconds, delay: 400.ms),
      ],
    );
  }
}

class _ShimmerLine extends StatelessWidget {
  const _ShimmerLine({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        color: AppColors.bgCardLight,
        borderRadius: BorderRadius.circular(7),
      ),
    );
  }
}

// ─── Icon Action Button ───────────────────────────────────────────

class _IconActionButton extends StatelessWidget {
  const _IconActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
