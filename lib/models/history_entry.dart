import 'dart:convert';

/// A single saved translation, shown as a card in the history list.
class HistoryEntry {
  final String id;
  final String sourceText;
  final String sourceLanguageName;
  final String translatedText;
  final String targetLanguageName;
  final DateTime createdAt;

  const HistoryEntry({
    required this.id,
    required this.sourceText,
    required this.sourceLanguageName,
    required this.translatedText,
    required this.targetLanguageName,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'sourceText': sourceText,
        'sourceLanguageName': sourceLanguageName,
        'translatedText': translatedText,
        'targetLanguageName': targetLanguageName,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        id: json['id'] as String,
        sourceText: json['sourceText'] as String,
        sourceLanguageName: json['sourceLanguageName'] as String,
        translatedText: json['translatedText'] as String,
        targetLanguageName: json['targetLanguageName'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  static String encodeList(List<HistoryEntry> entries) =>
      jsonEncode(entries.map((e) => e.toJson()).toList());

  static List<HistoryEntry> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
