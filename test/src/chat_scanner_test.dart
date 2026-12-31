import 'dart:math';

import 'package:chat_analyzer_ui/src/analysis/chat_scanner.dart';
import 'package:test/test.dart';

void main() {
  List<String> read(String text) => [
    for (final m in ChatScanner.scan(text))
      '${m.author}|${m.content}|${m.dateTime.toString().substring(0, 19)}',
  ];

  String two(int n) => n.toString().padLeft(2, '0');
  String half(int h, String am, String pm) => h < 12 ? am : pm;
  int h12(int h) => h % 12 == 0 ? 12 : h % 12;

  // How each phone writes the header of a message.
  final formats = <String, String Function(DateTime t, String author)>{
    'Android 24 h': (t, a) =>
        '${t.day}/${t.month}/${two(t.year % 100)}, '
        '${two(t.hour)}:${two(t.minute)} - $a: ',
    'Android 12 h': (t, a) =>
        '${t.day}/${t.month}/${t.year}, ${h12(t.hour)}:${two(t.minute)}'
        '\u202F${half(t.hour, 'a.\u00A0m.', 'p.\u00A0m.')} - $a: ',
    'Android EE. UU.': (t, a) =>
        '${t.month}/${t.day}/${two(t.year % 100)}, '
        '${h12(t.hour)}:${two(t.minute)} ${half(t.hour, 'AM', 'PM')} - $a: ',
    'Alemán': (t, a) =>
        '${two(t.day)}.${two(t.month)}.${two(t.year % 100)}, '
        '${two(t.hour)}:${two(t.minute)} - $a: ',
    'iOS': (t, a) =>
        '\u200E[${t.day}/${t.month}/${two(t.year % 100)}, '
        '${t.hour}:${two(t.minute)}:00] $a: \u200E',
    'ISO': (t, a) =>
        '${t.year}-${two(t.month)}-${two(t.day)}, '
        '${two(t.hour)}:${two(t.minute)} - $a: ',
  };

  formats.forEach((name, header) {
    test('$name: se recuperan los mensajes escritos', () {
      final random = Random(3);
      const authors = ['Ana', 'José Ñandú 🐱', '+593 99 123 4567', 'M. d\'A-B'];
      const lines = [
        'hola',
        'nota: comprar 1/2 kilo - urgente: hoy',
        'el jefe creó el grupo',
        '12/5 a las 10:30 - reunión',
        '¿qué? 😀',
        '[ok] 3.5',
      ];
      for (final newline in ['\n', '\r\n']) {
        for (var round = 0; round < 40; round++) {
          var t = DateTime(2024, 1, 20);
          final text = StringBuffer('Exportado\n');
          final expected = <String>[];
          for (var i = 0; i < 40; i++) {
            t = t.add(Duration(minutes: random.nextInt(3000)));
            final author = authors[random.nextInt(authors.length)];
            final content = List.generate(
              random.nextInt(3) + 1,
              (_) => lines[random.nextInt(lines.length)],
            );
            text.write(header(t, author) + content.join(newline) + newline);
            expected.add(
              '$author|${content.join('\n')}|${t.toString().substring(0, 19)}',
            );
          }
          expect(read(text.toString()), expected);
        }
      }
    });
  });

  test('los avisos del grupo no son mensajes ni se pegan al anterior', () {
    expect(
      read(
        '1/5/24, 08:00 - Los mensajes y las llamadas están cifrados.\n'
        '1/5/24, 08:00 - Ana: Hola\n'
        '1/5/24, 08:01 - Ana añadió a Beto\n'
        '1/5/24, 08:01 - Ana cambió el asunto de "x" a "Viaje: junio"\n'
        '1/5/24, 08:02 - Beto: Gracias',
      ),
      ['Ana|Hola|2024-05-01 08:00:00', 'Beto|Gracias|2024-05-01 08:02:00'],
    );
  });

  test('el orden de la fecha se decide con todo el archivo', () {
    // Before: 5 January 2025.
    expect(read('5/13/24, 08:00 - Ana: x').single, 'Ana|x|2024-05-13 08:00:00');
    expect(read('13/5/24, 08:00 - Ana: x').single, 'Ana|x|2024-05-13 08:00:00');
    // The second date settles the first.
    expect(
      read('5/6/24, 08:00 - Ana: x\n5/13/24, 08:00 - Ana: y').first,
      'Ana|x|2024-05-06 08:00:00',
    );
    // No number above 12: only month/day keeps the sequence.
    expect(
      read(
        '1/9/24, 08:00 - A: x\n2/3/24, 08:00 - A: y\n3/1/24, 08:00 - A: z',
      ).map((m) => m.split('|').last),
      ['2024-01-09 08:00:00', '2024-02-03 08:00:00', '2024-03-01 08:00:00'],
    );
    // Nothing settles it: day/month.
    expect(read('1/5/24, 08:00 - A: x').single, 'A|x|2024-05-01 08:00:00');
  });

  test('lo que no es una cabecera sigue siendo texto', () {
    for (final line in [
      '32/13/24, 08:00 - Ana: x',
      '31/2/24, 08:00 - Ana: x',
      '1/5/24, 25:00 - Ana: x',
      '1/5/24, 13:00 PM - Ana: x',
      '1/5/24 - Ana: x',
      '1-5/24, 08:00 - Ana: x',
      '[1/5/24, 08:00 - Ana: x',
      '123',
      '',
    ]) {
      expect(read('1/5/24, 07:00 - Beto: a\n$line\nb').single, contains('b|'));
      expect(ChatScanner.hasMessages(line), isFalse, reason: line);
    }
  });

  test('casos límite', () {
    expect(read(''), isEmpty);
    expect(read('\n\n'), isEmpty);
    expect(read('1/5/24, 08:00 - Ana: ').single, 'Ana||2024-05-01 08:00:00');
    expect(read('1/5/24, 08:00 - Ana:').single, 'Ana||2024-05-01 08:00:00');
    expect(read('1/5/24, 8:00 - A: a').single, 'A|a|2024-05-01 08:00:00');
    expect(ChatScanner.hasMessages('1/5/24, 08:00 - Ana: x'), isTrue);
    expect(ChatScanner.hasMessages('texto: normal\nsin fechas'), isFalse);
  });

  test('cortar el archivo antes de una cabecera no cambia el resultado', () {
    final parts = [
      for (var i = 13; i < 29; i++) '$i/5/24, 08:00 - Ana: m$i\nsigue\n',
    ];
    final whole = read(parts.join());
    for (var cut = 0; cut <= parts.length; cut++) {
      expect([
        ...read(parts.take(cut).join()),
        ...read(parts.skip(cut).join()),
      ], whole);
    }
  });
}
