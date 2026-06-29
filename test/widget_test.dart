import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:translator_ml_app/main.dart';

void main() {
  testWidgets('shows the translator input, dropdown, and translate button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TranslatorApp());

    expect(find.text('Text to translate'), findsOneWidget);
    expect(find.text('Translate to'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Translate'), findsOneWidget);
    expect(find.text('No saved translations yet.'), findsOneWidget);
  });
}
