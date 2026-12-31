// The statements proved in formal/ checked against the Dart code with random data.
import 'dart:math';

import 'package:chat_analyzer_ui/src/analysis/chat_parser.dart';
import 'package:chat_analyzer_ui/src/analysis/equity.dart';
import 'package:chat_analyzer_ui/src/analysis/interaction_analyzer.dart';
import 'package:chat_analyzer_ui/src/analysis/message_metrics.dart';
import 'package:test/test.dart';

import 'mock_message.dart';
import 'sentiment_sample.dart';

void main() {
  final random = Random(7);
  void repeat(void Function() body) {
    for (var i = 0; i < 300; i++) {
      body();
    }
  }

  InteractionAnalyzer randomChat(int people) {
    var t = 0;
    return InteractionAnalyzer([
      for (var i = random.nextInt(80) + 1; i > 0; i--)
        mockMessage(
          'P${random.nextInt(people)}',
          minutesOffset: t += random.nextInt(8) == 0 ? 300 : random.nextInt(3),
        ),
    ]);
  }

  int sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);

  group('equity', () {
    test('extremos: monopolio 0, reparto igual 1', () {
      expect(equity([100, 0, 0, 0]), 0);
      expect(equity([7, 7, 7]), 1);
      expect(equity([5]), isNull);
      expect(equity([0, 0]), isNull);
    });

    test(
      'siempre entre 0 y 1, igual a la definición, sin alterar la lista',
      () {
        repeat(() {
          final values = List.generate(
            random.nextInt(8) + 2,
            (_) => random.nextInt(50),
          );
          final copy = [...values];
          final result = equity(values);
          expect(values, copy);
          if (result == null) return;
          var pairs = 0;
          for (var i = 0; i < values.length; i++) {
            for (var j = 0; j < i; j++) {
              pairs += (values[i] - values[j]).abs();
            }
          }
          expect(result, inInclusiveRange(0, 1));
          expect(
            result,
            closeTo(1 - pairs / ((values.length - 1) * sum(values)), 1e-12),
          );
        });
      },
    );
  });

  group('conversaciones', () {
    test('la segmentación no pierde ni reordena mensajes', () {
      repeat(() {
        final analyzer = randomChat(3);
        final all = analyzer
            .segmentConversations(thresholdInMinutes: 1e6)
            .single
            .messages;
        final parts = analyzer.segmentConversations(thresholdInMinutes: 60);
        expect(parts.expand((c) => c.messages), all);
        expect(parts.every((c) => c.messages.isNotEmpty), isTrue);
      });
    });

    test('respuestas + inicios = turnos = respondidos + cierres', () {
      repeat(() {
        final analyzer = randomChat(4);
        final conversations = analyzer.segmentConversations();
        final starters = analyzer.calculateConversationStarters(conversations);
        final enders = analyzer.calculateConversationEnders(conversations);
        final metrics = analyzer.calculateInteractionMetrics();
        metrics.replyRates.forEach((name, rate) {
          final given = sum(metrics.whoRepliesToWhom[name]?.values ?? []);
          expect(given + (starters[name] ?? 0), rate.turns);
          expect(rate.answered + (enders[name] ?? 0), rate.turns);
          expect(rate.rate, inInclusiveRange(0, 1));
          expect(metrics.whoRepliesToWhom[name]?[name], isNull);
        });
      });
    });

    test('entre dos personas la reciprocidad es forzosa', () {
      repeat(() {
        final analyzer = randomChat(2);
        final replies = analyzer.calculateInteractionMetrics().whoRepliesToWhom;
        final ab = replies['P0']?['P1'] ?? 0, ba = replies['P1']?['P0'] ?? 0;
        expect(
          (ab - ba).abs(),
          lessThanOrEqualTo(analyzer.segmentConversations().length),
        );
      });
    });

    test('la mediana resiste una respuesta muy tardía', () {
      final metrics = InteractionAnalyzer([
        for (var i = 0; i < 5; i++) ...[
          mockMessage('A', minutesOffset: i * 1000),
          mockMessage('B', minutesOffset: i * 1000 + (i == 4 ? 600 : 1)),
        ],
      ]).calculateInteractionMetrics(thresholdInMinutes: 700);
      expect(metrics.medianResponseTime['B'], const Duration(minutes: 1));
    });

    test('se conserva el orden de los mensajes del mismo minuto', () {
      final lines = [
        for (var i = 0; i < 60; i++)
          '01/02/2024, 10:00 - ${i.isEven ? 'Ana' : 'Beto'}: mensaje $i',
      ];
      final analysis = ChatParserOptimized().parse(lines.join('\n'));
      expect(analysis.allMessagesChronological.map((m) => m.content), [
        for (var i = 0; i < 60; i++) 'mensaje $i',
      ]);
      final metrics = analysis.interactionAnalyzer
          .calculateInteractionMetrics();
      expect(metrics.whoRepliesToWhom['Beto']!['Ana'], 30);
      expect(metrics.whoRepliesToWhom['Ana']!['Beto'], 29);
    });
  });

  group('mensajes', () {
    test('cotas de las fórmulas', () {
      repeat(() {
        final p = random.nextDouble() * 20, n = random.nextDouble() * 20;
        expect(valenceOf(p, n).abs(), lessThan(1));
        expect(valenceOf(p, n), closeTo(-valenceOf(n, p), 1e-12));
        expect(valenceOf(p + 1, n), greaterThan(valenceOf(p, n)));
        expect(ambivalenceOf(p, n), inInclusiveRange(0, 1));
        final xs = List.generate(5, (_) => random.nextDouble());
        expect(combineSignals(xs), inInclusiveRange(0, 1));
        expect(
          combineSignals([...xs, 0.3]),
          greaterThanOrEqualTo(combineSignals(xs)),
        );
      });
      expect(ambivalenceOf(0, 0), 0);
      expect(ambivalenceOf(3, 3), 1);
    });

    test('vocabulario: no favorece a quien escribe más', () {
      expect(expectedDistinctWords([1, 2, 3]), isNull);
      expect(expectedDistinctWords([80]), closeTo(1, 1e-9));
      expect(expectedDistinctWords(List.filled(60, 1)), closeTo(50, 1e-9));
      final few = expectedDistinctWords(List.filled(20, 5))!;
      final many = expectedDistinctWords(List.filled(20, 500))!;
      expect(many, closeTo(few, 2));
    });

    test('aspectos independientes del signo', () {
      final a = MessageAnalyzer();
      expect(a.analyze('¿Vienes mañana?').isQuestion, isTrue);
      expect(a.analyze('Mira https://example.com/?q=1').isQuestion, isFalse);
      expect(a.analyze('Salgo a las 8').hasSignal, isFalse);
      expect(
        a.analyze('ODIO ESTO!!!').intensity,
        greaterThan(a.analyze('odio esto').intensity),
      );
      expect(a.analyze('Te amo pero estoy triste').ambivalence, greaterThan(0));
      expect(a.analyze('No sirve para nada').valence, lessThan(0));
      for (final text in ['', '   ', '😀', '!!!', 'jajaja', '\n', "'"]) {
        expect(a.analyze(text).valence.abs(), lessThan(1));
      }
    });

    test('no empeora con la muestra etiquetada a mano', () {
      final a = MessageAnalyzer();
      int hits(List<(String, int)> sample) => sample
          .where((e) => valenceSign(a.analyze(e.$1).valence) == e.$2)
          .length;
      expect(hits(sentimentSample), greaterThanOrEqualTo(47));
      expect(hits(heldOutSample), greaterThanOrEqualTo(25));
    });
  });
}
