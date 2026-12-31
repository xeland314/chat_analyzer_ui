import 'package:test/test.dart';
import 'package:chat_analyzer_ui/src/analysis/interaction_analyzer.dart';
import 'mock_message.dart'; // Asumiendo que esta es la ruta de tu función mockMessage

void main() {
  group('InteractionAnalyzer - segmentConversations', () {
    // Usaremos un umbral fijo de 15 minutos para la mayoría de las pruebas

    test('Lista vacía: Debe devolver una lista vacía de Conversation', () {
      final analyzer = InteractionAnalyzer([]);
      final conversations = analyzer.segmentConversations(
        thresholdInMinutes: 15.0,
      );
      expect(conversations, isEmpty);
    });

    test(
      'Umbral Automático: Debe usar estimateNaturalThreshold si no se proporciona threshold',
      () {
        // Gaps: [10, 30]. Por defecto (50mo percentil): 20.0.
        final messages = [
          mockMessage('A', minutesOffset: 0),
          mockMessage('B', minutesOffset: 10),
          mockMessage('C', minutesOffset: 40),
          mockMessage('D', minutesOffset: 45),
        ];
        final analyzer = InteractionAnalyzer(messages);

        // El umbral automático es 20.0 minutos.
        final conversations = analyzer.segmentConversations();

        expect(
          conversations.length,
          2,
          reason:
              'Debe haber 2 conversaciones usando el umbral automático (20 min).',
        );
        expect(
          conversations.first.messages.length,
          2,
          reason: 'Primera conv (A, B).',
        );
        expect(
          conversations.last.messages.length,
          2,
          reason: 'Segunda conv (C, D).',
        );
      },
    );

    test('Sin Quiebres: Todos los mensajes están dentro del umbral', () {
      final messages = [
        mockMessage('A', minutesOffset: 0),
        mockMessage('B', minutesOffset: 5),
        mockMessage('C', minutesOffset: 10),
      ];
      final analyzer = InteractionAnalyzer(messages);

      final conversations = analyzer.segmentConversations(
        thresholdInMinutes: 15.0,
      );

      expect(
        conversations.length,
        1,
        reason: 'Solo debe haber una conversación.',
      );
      expect(
        conversations.first.messages.length,
        3,
        reason: 'Debe contener todos los mensajes.',
      );
      expect(conversations.first.startTime, equals(messages.first.dateTime));
      expect(conversations.first.endTime, equals(messages.last.dateTime));
    });

    test('Múltiples Quiebres: El chat se segmenta correctamente', () {
      final messages = [
        mockMessage('A', minutesOffset: 0), // Conv 1: Mensaje 1
        mockMessage('B', minutesOffset: 5), // Conv 1: Mensaje 2 (Gap 5)
        mockMessage(
          'C',
          minutesOffset: 30,
        ), // Conv 2: Mensaje 3 (Gap 25 > 15) -> Quiebre
        mockMessage('D', minutesOffset: 35), // Conv 2: Mensaje 4 (Gap 5)
        mockMessage(
          'E',
          minutesOffset: 60,
        ), // Conv 3: Mensaje 5 (Gap 25 > 15) -> Quiebre
        mockMessage('F', minutesOffset: 65), // Conv 3: Mensaje 6 (Gap 5)
      ];
      final analyzer = InteractionAnalyzer(messages);

      final conversations = analyzer.segmentConversations(
        thresholdInMinutes: 15.0,
      );

      expect(
        conversations.length,
        3,
        reason: 'Debe haber tres conversaciones.',
      );
      expect(conversations[0].messages.length, 2);
      expect(conversations[1].messages.length, 2);
      expect(conversations[2].messages.length, 2);
    });

    // 🚨 CORRECCIÓN AQUÍ: Aumentar el umbral para evitar el quiebre.
    test(
      'Primer/Último Mensaje: Todos los mensajes deben estar incluidos y en orden',
      () {
        final messages = [
          mockMessage('Start', minutesOffset: 0),
          mockMessage('Mid', minutesOffset: 10),
          mockMessage('End', minutesOffset: 60), // Gap de 50 minutos.
        ];
        final analyzer = InteractionAnalyzer(messages);

        final conversations = analyzer.segmentConversations(
          // 🚨 Aumentado a 60.0. 50 min < 60 min. Evita el quiebre.
          thresholdInMinutes: 60.0,
        );

        expect(
          conversations.length,
          1,
          reason: 'Debe haber 1 conversación (Umbral > 50).',
        );
        expect(
          conversations.first.messages.length,
          3,
          reason: 'Se deben incluir todos los 3 mensajes.',
        );
      },
    );
  });

  // ----------------------------------------------------
  // GRUPO DE TESTS DE ESTIMATE NATURAL THRESHOLD
  // ----------------------------------------------------
  group('InteractionAnalyzer - estimateNaturalThreshold', () {
    test('Debe devolver 60.0 por defecto si el chat tiene 0 o 1 mensaje', () {
      final analyzerEmpty = InteractionAnalyzer([]);
      expect(
        analyzerEmpty.estimateNaturalThreshold(),
        equals(60.0),
        reason: 'Debe devolver el fallback para chats vacíos.',
      );

      final analyzerOneMsg = InteractionAnalyzer([
        mockMessage('A', minutesOffset: 0),
      ]);
      expect(
        analyzerOneMsg.estimateNaturalThreshold(),
        equals(60.0),
        reason: 'Debe devolver el fallback para chats con un solo mensaje.',
      );
    });

    InteractionAnalyzer withGaps(List<int> gaps) {
      var t = 0;
      return InteractionAnalyzer([
        mockMessage('A', minutesOffset: 0),
        for (final g in gaps) mockMessage('B', minutesOffset: t += g),
      ]);
    }

    test('Separa las pausas cortas de las largas', () {
      final threshold = withGaps([
        for (var i = 0; i < 20; i++) ...[1, 2, 0, 3, 1, 500],
      ]).estimateNaturalThreshold();
      expect(threshold, inInclusiveRange(15, 499));
    });

    test('No depende de cuántos mensajes haya entre pausas', () {
      // Con el percentil 90 el segundo chat se partía en el doble de trozos.
      for (final perConversation in [5, 50]) {
        final analyzer = withGaps([
          for (var i = 0; i < 10; i++) ...[
            for (var j = 0; j < perConversation; j++) j % 4,
            600,
          ],
        ]);
        expect(analyzer.segmentConversations(), hasLength(11));
      }
    });

    test('Todas las pausas iguales: valor por defecto', () {
      expect(withGaps([20, 20, 20]).estimateNaturalThreshold(), 60);
      expect(withGaps([0, 0, 0]).estimateNaturalThreshold(), 60);
    });

    test('Se mantiene entre 15 minutos y 12 horas', () {
      expect(withGaps([0, 1, 1, 0]).estimateNaturalThreshold(), 15);
      expect(withGaps([5000, 90000]).estimateNaturalThreshold(), 720);
    });
  });
}
