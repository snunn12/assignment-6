/// Thrown when the user hits Translate without entering any text.
class EmptyInputException implements Exception {
  const EmptyInputException();
}

/// Thrown when ML Kit's language identifier cannot determine the language
/// of the input text (it returns the 'und' / undetermined code), or
/// determines a language that on-device translation doesn't support.
class LanguageNotDetectedException implements Exception {
  const LanguageNotDetectedException();
}

/// Thrown when language identification or on-device translation fails for
/// any other reason (e.g. model download failure).
class TranslationFailedException implements Exception {
  final String message;
  const TranslationFailedException(this.message);
}
