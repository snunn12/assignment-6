import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// A language offered in the target-language dropdown.
class AppLanguage {
  final String displayName;
  final TranslateLanguage translateLanguage;

  const AppLanguage({required this.displayName, required this.translateLanguage});

  String get bcpCode => translateLanguage.bcpCode;
}

/// The ten most widely spoken languages in the world (by total speakers),
/// used as the selectable translation targets.
const List<AppLanguage> topTenLanguages = [
  AppLanguage(displayName: 'English', translateLanguage: TranslateLanguage.english),
  AppLanguage(displayName: 'Mandarin Chinese', translateLanguage: TranslateLanguage.chinese),
  AppLanguage(displayName: 'Hindi', translateLanguage: TranslateLanguage.hindi),
  AppLanguage(displayName: 'Spanish', translateLanguage: TranslateLanguage.spanish),
  AppLanguage(displayName: 'French', translateLanguage: TranslateLanguage.french),
  AppLanguage(displayName: 'Arabic', translateLanguage: TranslateLanguage.arabic),
  AppLanguage(displayName: 'Bengali', translateLanguage: TranslateLanguage.bengali),
  AppLanguage(displayName: 'Portuguese', translateLanguage: TranslateLanguage.portuguese),
  AppLanguage(displayName: 'Russian', translateLanguage: TranslateLanguage.russian),
  AppLanguage(displayName: 'Urdu', translateLanguage: TranslateLanguage.urdu),
];

/// Looks up the display name for a BCP-47 code, falling back to the code
/// itself when it isn't one of the ten dropdown languages (the detected
/// source language can be any language ML Kit supports).
String displayNameForBcpCode(String bcpCode) {
  for (final language in topTenLanguages) {
    if (language.bcpCode == bcpCode) return language.displayName;
  }
  return bcpCode.toUpperCase();
}
