import 'dart:io';

import 'package:chat_analyzer_ui/l10n/app_localizations.dart';
import 'package:chat_analyzer_ui/src/analysis/analysis_service.dart';
import 'package:chat_analyzer_ui/src/models/chat_analysis.dart';
import 'package:chat_analyzer_ui/ui/results/analysis_result_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ChatAnalysis analysis;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    analysis = await AnalysisService().getAnalysis(
      File('assets/sample_test_chat.txt').readAsStringSync(),
      id: 'test',
    );
  });

  Future<void> pumpResults(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AnalysisResultView(
          analysis: analysis,
          displayCount: 5,
          ignoredWords: const {},
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> openExportMenu(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.share));
    await tester.pump(); // inicia la animación
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('el menú de exportar ofrece la imagen primero y TOON al final', (
    tester,
  ) async {
    await pumpResults(tester);
    await openExportMenu(tester);

    final values = tester
        .widgetList<PopupMenuItem<String>>(find.byType(PopupMenuItem<String>))
        .map((item) => item.value)
        .toList();
    expect(values, ['image', 'csv', 'json', 'yaml', 'toon', 'ai_summary']);
  });

  testWidgets('el resumen para IA se abre y no menciona TOON', (tester) async {
    await pumpResults(tester);
    await openExportMenu(tester);
    await tester.tap(find.text('Resumen para IA'));
    await tester.pump(); // inicia la animación
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Copiar resumen'), findsOneWidget);
    expect(find.textContaining('TOON'), findsNothing);
  });
}
