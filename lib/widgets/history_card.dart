import 'package:flutter/material.dart';

import '../models/history_entry.dart';

/// A card showing one saved translation, with a delete action that asks
/// the user to confirm (so they can choose to keep it instead).
class HistoryCard extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onDelete;

  const HistoryCard({super.key, required this.entry, required this.onDelete});

  Future<void> _confirmDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete translation?'),
        content: const Text('This saved translation will be removed from your history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final timeOfDay = entry.createdAt;
    final timestamp = '${timeOfDay.month}/${timeOfDay.day}/${timeOfDay.year}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.sourceLanguageName} → ${entry.targetLanguageName}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                Text(timestamp, style: Theme.of(context).textTheme.labelSmall),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
            Text(entry.sourceText, maxLines: 3, overflow: TextOverflow.ellipsis),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Divider(height: 1),
            ),
            Text(
              entry.translatedText,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
