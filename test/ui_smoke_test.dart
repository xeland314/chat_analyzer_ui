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

  Future<void> pumpResults(WidgetTester tester, {ChatAnalysis? chat}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AnalysisResultView(
          analysis: chat ?? analysis,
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

  Future<ChatAnalysis> chatOf(List<String> authors) =>
      AnalysisService().getAnalysis(
        [
          for (final (i, author) in authors.indexed)
            '01/02/2024, ${10 + i ~/ 60}:${(i % 60).toString().padLeft(2, '0')}'
                ' - $author: Hola, me gusta mucho $i',
        ].join('\n'),
        id: authors.join(),
      );

  testWidgets('los resultados se ven con 1, 2 y 3 personas', (tester) async {
    // The test font is much wider than the real one.
    tester.view.physicalSize = const Size(480, 9000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final people in [
      ['Ana'],
      ['Ana', 'Beto'],
      ['Ana', 'Beto', 'Caro'],
    ]) {
      final chat = await chatOf([for (var i = 0; i < 15; i++) ...people]);
      await tester.pumpWidget(const SizedBox());
      await pumpResults(tester, chat: chat);
      expect(tester.takeException(), isNull, reason: '$people');
      expect(
        find.text('Relaciones Clave'),
        people.length == 3 ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('¿A quién le responden más?'),
        people.length > 1 ? findsOneWidget : findsNothing,
      );

      if (people.length == 3) {
        // 3 people in a fixed round: 3 pairs, each replying one way.
        expect(find.byIcon(Icons.arrow_forward), findsNWidgets(3));
        expect(find.textContaining('Conversaciones: 1.'), findsOneWidget);
      }

      await tester.tap(find.byType(ExpansionTile).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: '$people');
      expect(find.text('Forma de Escribir'), findsOneWidget);
    }
  });

  testWidgets('"Top N de M" no confunde los números', (tester) async {
    await pumpResults(tester);
    await tester.scrollUntilVisible(
      find.textContaining('transiciones'),
      800,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Top 3 de 9 transiciones'), findsOneWidget);
  });
}
