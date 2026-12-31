import 'package:test/test.dart';
import 'package:chat_analyzer_ui/src/analysis/interaction_analyzer.dart';
import 'mock_message.dart';

void main() {
  group('InteractionAnalyzer - Inicialización y Ordenamiento', () {
    // Crear mensajes desordenados intencionalmente
    final messageA = mockMessage('Charlie', minutesOffset: 30); // Último
    final messageB = mockMessage('Beta', minutesOffset: 10); // Segundo
    final messageC = mockMessage('Alpha', minutesOffset: 5); // Primero

    final unsortedMessages = [messageA, messageB, messageC];

    test(
      'El constructor debe ordenar correctamente la lista interna de mensajes por fecha',
      () {
        // Act
        final analyzer = InteractionAnalyzer(unsortedMessages);

        final messages = analyzer
            .segmentConversations(thresholdInMinutes: 1000)
            .single
            .messages;
        expect(messages.map((m) => m.author), ['Alpha', 'Beta', 'Charlie']);
      },
    );

    test('Debe manejar una lista de mensajes vacía sin errores', () {
      final analyzer = InteractionAnalyzer([]);
      // Prueba un método que depende del estado interno para asegurar que no falla.
      expect(
        analyzer.estimateNaturalThreshold(),
        equals(60.0),
        reason: 'Debe devolver el valor por defecto para chats vacíos.',
      );
    });
  });
}
