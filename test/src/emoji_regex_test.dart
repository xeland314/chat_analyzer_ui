import 'dart:math';

import 'package:chat_analyzer_ui/src/analysis/emoji_regex.dart';
import 'package:test/test.dart';

void main() {
  test('extrae lo mismo que la expresión completa sobre todo el texto', () {
    // Pieces that combine into sequences, broken sequences and plain text.
    const pieces = [
      'a', 'ñ', ' ', '\n', '.', '1', '#', '*', '\uFE0F', '\u20E3', '\u200D', //
      '👨',
      '👩',
      '👧',
      '👦',
      '🏽',
      '🏿',
      '❤',
      '🔥',
      '🇪',
      '🇨',
      '🇺',
      '🇸',
      '😀',
      '©', '®', '™', '—', '…', '中', '\uD83D', '\uDE00', '🏴', '\u{E0067}',
      '⚧', '🏳', '🌈', '🫱', '🫲', '♀',
    ];
    final random = Random(5);
    var found = 0;
    for (var i = 0; i < 20000; i++) {
      final text = [
        for (var k = random.nextInt(14); k >= 0; k--)
          pieces[random.nextInt(pieces.length)],
      ].join();
      final expected = [
        for (final m in EmojiRegex.emoji.allMatches(text)) m[0]!,
      ];
      found += expected.length;
      expect(EmojiRegex.extract(text), expected, reason: '${text.runes}');
    }
    expect(found, greaterThan(10000));
  });

  test('secuencias compuestas y texto sin emojis', () {
    expect(EmojiRegex.extract('Hola 👨‍👩‍👧 y 🇪🇨, 1️⃣ ❤️‍🔥'), [
      '👨‍👩‍👧',
      '🇪🇨',
      '1️⃣',
      '❤️‍🔥',
    ]);
    expect(EmojiRegex.extract('A las 10:30 — listo…'), isEmpty);
    expect(EmojiRegex.extract(''), isEmpty);
  });
}
