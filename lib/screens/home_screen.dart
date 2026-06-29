import 'package:flutter/material.dart';

import '../models/app_language.dart';
import '../models/history_entry.dart';
import '../services/history_service.dart';
import '../services/translation_exceptions.dart';
import '../services/translation_service.dart';
import '../widgets/history_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _inputController = TextEditingController();
  final _translationService = TranslationService();
  final _historyService = HistoryService();

  AppLanguage _targetLanguage = topTenLanguages.first;
  bool _isTranslating = false;
  String? _errorMessage;
  TranslationResult? _result;
  List<HistoryEntry> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _translationService.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final history = await _historyService.loadHistory();
    if (!mounted) return;
    setState(() => _history = history);
  }

  Future<void> _onTranslatePressed() async {
    setState(() {
      _isTranslating = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      final result = await _translationService.translate(
        text: _inputController.text,
        targetLanguage: _targetLanguage,
      );
      setState(() => _result = result);
    } on EmptyInputException {
      setState(() => _errorMessage = 'Please enter some text to translate.');
    } on LanguageNotDetectedException {
      setState(() => _errorMessage =
          "We couldn't detect the language of this text. Try a longer or clearer phrase.");
    } on TranslationFailedException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  Future<void> _onSavePressed() async {
    final result = _result;
    if (result == null) return;

    final entry = HistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sourceText: _inputController.text.trim(),
      sourceLanguageName: result.sourceLanguageName,
      translatedText: result.translatedText,
      targetLanguageName: _targetLanguage.displayName,
      createdAt: DateTime.now(),
    );

    final updated = [entry, ..._history];
    setState(() => _history = updated);
    await _historyService.saveAll(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved to history')),
      );
    }
  }

  Future<void> _onDeleteEntry(String id) async {
    final updated = _history.where((e) => e.id != id).toList();
    setState(() => _history = updated);
    await _historyService.saveAll(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ML Translator')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _inputController,
            maxLines: 5,
            minLines: 3,
            decoration: InputDecoration(
              labelText: 'Text to translate',
              hintText: 'Enter or edit text here…',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                tooltip: 'Clear',
                onPressed: () => setState(() {
                  _inputController.clear();
                  _result = null;
                  _errorMessage = null;
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AppLanguage>(
            initialValue: _targetLanguage,
            decoration: const InputDecoration(
              labelText: 'Translate to',
              border: OutlineInputBorder(),
            ),
            items: topTenLanguages
                .map((language) => DropdownMenuItem(
                      value: language,
                      child: Text(language.displayName),
                    ))
                .toList(),
            onChanged: (language) {
              if (language != null) setState(() => _targetLanguage = language);
            },
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isTranslating ? null : _onTranslatePressed,
            icon: _isTranslating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.translate),
            label: const Text('Translate'),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            _ErrorBanner(message: _errorMessage!),
          ],
          if (_result != null) ...[
            const SizedBox(height: 16),
            _ResultCard(
              result: _result!,
              targetLanguageName: _targetLanguage.displayName,
              onSave: _onSavePressed,
            ),
          ],
          const SizedBox(height: 24),
          Text('History', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No saved translations yet.'),
            )
          else
            ..._history.map(
              (entry) => HistoryCard(
                entry: entry,
                onDelete: () => _onDeleteEntry(entry.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: colors.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: colors.onErrorContainer)),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final TranslationResult result;
  final String targetLanguageName;
  final VoidCallback onSave;

  const _ResultCard({
    required this.result,
    required this.targetLanguageName,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detected: ${result.sourceLanguageName} → $targetLanguageName',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            SelectableText(
              result.translatedText,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onSave,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
