import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../models/app_language.dart';
import 'translation_exceptions.dart';

/// The outcome of a successful translation.
class TranslationResult {
  final String sourceLanguageName;
  final String translatedText;

  const TranslationResult({
    required this.sourceLanguageName,
    required this.translatedText,
  });
}

/// Detects the language of input text and translates it on-device using
/// Google ML Kit, downloading any required language models on demand.
class TranslationService {
  final LanguageIdentifier _languageIdentifier =
      LanguageIdentifier(confidenceThreshold: 0.5);
  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  Future<TranslationResult> translate({
    required String text,
    required AppLanguage targetLanguage,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw const EmptyInputException();
    }

    final String bcpCode;
    try {
      bcpCode = await _languageIdentifier.identifyLanguage(trimmed);
    } catch (e) {
      throw TranslationFailedException('Language detection failed: $e');
    }

    if (bcpCode == _languageIdentifier.undeterminedLanguageCode) {
      throw const LanguageNotDetectedException();
    }

    final sourceLanguage = BCP47Code.fromRawValue(bcpCode);
    if (sourceLanguage == null) {
      // ML Kit identified a language that on-device translation doesn't support.
      throw const LanguageNotDetectedException();
    }

    final translator = OnDeviceTranslator(
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage.translateLanguage,
    );

    try {
      await _ensureModelDownloaded(sourceLanguage.bcpCode);
      await _ensureModelDownloaded(targetLanguage.bcpCode);
      final translatedText = await translator.translateText(trimmed);
      return TranslationResult(
        sourceLanguageName: displayNameForBcpCode(sourceLanguage.bcpCode),
        translatedText: translatedText,
      );
    } catch (e) {
      throw TranslationFailedException('Translation failed: $e');
    } finally {
      await translator.close();
    }
  }

  Future<void> _ensureModelDownloaded(String bcpCode) async {
    final alreadyDownloaded = await _modelManager.isModelDownloaded(bcpCode);
    if (!alreadyDownloaded) {
      await _modelManager.downloadModel(bcpCode, isWifiRequired: false);
    }
  }

  Future<void> dispose() => _languageIdentifier.close();
}
