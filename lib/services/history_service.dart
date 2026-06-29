import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_entry.dart';

/// Persists translation history as a JSON blob in shared preferences.
class HistoryService {
  static const _storageKey = 'translation_history';

  Future<List<HistoryEntry>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    return HistoryEntry.decodeList(raw);
  }

  Future<void> saveAll(List<HistoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, HistoryEntry.encodeList(entries));
  }
}
