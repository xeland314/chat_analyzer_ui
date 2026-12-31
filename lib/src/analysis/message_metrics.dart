import 'dart:math' as math;

import 'package:dart_sentiment/dart_sentiment.dart'
    show emojis, en, emoticon, es;

import 'emoji_regex.dart';
import 'stopwords_spanish.dart';

/// Independent measures of a single message.
///
/// The bounds stated here are proved in `formal/ChatAnalyzer/Messages.lean`.
class MessageMetrics {
  /// Emotional sign, strictly between -1 (negative) and 1 (positive).
  final double valence;

  /// How much positive and negative load coexist: 0 (one side only) to 1 (tied).
  final double ambivalence;

  /// Expressive energy regardless of sign: 0 (flat) to 1.
  final double intensity;

  /// Whether any word, emoji or laugh with emotional load was recognised.
  /// Without it, a valence of 0 means "unknown" rather than "neutral".
  final bool hasSignal;

  final bool isQuestion;

  const MessageMetrics({
    this.valence = 0,
    this.ambivalence = 0,
    this.intensity = 0,
    this.hasSignal = false,
    this.isQuestion = false,
  });

  static const none = MessageMetrics();
}

/// Valences within this distance of 0 are neutral. Used by every view.
const double neutralValence = 0.05;

/// -1, 0 or 1.
int valenceSign(double valence) => valence > neutralValence
    ? 1
    : valence < -neutralValence
    ? -1
    : 0;

/// `(p - n) / (p + n + k)`: never saturates, symmetric and increasing in [p].
double valenceOf(double p, double n, {double k = 2}) => (p - n) / (p + n + k);

/// `2 min(p, n) / (p + n)`.
double ambivalenceOf(double p, double n) =>
    p + n == 0 ? 0 : 2 * math.min(p, n) / (p + n);

/// `1 - Π (1 - xᵢ)`: combines signals in [0, 1] without leaving [0, 1].
double combineSignals(Iterable<double> signals) =>
    1 - signals.fold(1.0, (calm, x) => calm * (1 - x));

/// Expected number of different words among [sample] words picked at random
/// (Hurlbert's rarefaction). Unlike counting different words, it does not favour
/// whoever writes more. Null when there are fewer than [sample] words.
double? expectedDistinctWords(Iterable<int> frequencies, {int sample = 50}) {
  final total = frequencies.fold(0, (a, b) => a + b);
  if (total < sample) return null;
  var expected = 0.0;
  for (final f in frequencies) {
    var absent = 1.0; // probability that the word is missing from the sample
    for (var i = 0; i < sample && absent > 0; i++) {
      absent *= math.max(0, total - f - i) / (total - i);
    }
    expected += 1 - absent;
  }
  return expected;
}

/// Lexicon-based analyzer for Spanish and English chat messages.
class MessageAnalyzer {
  static const _negators = {
    'no',
    'ni',
    'nunca',
    'jamás',
    'jamas',
    'tampoco',
    'sin',
    'nada',
    'nadie',
    'not',
    'never',
    'without',
    "don't",
    "doesn't",
    "didn't",
    "isn't",
    "wasn't",
    "aren't",
    "can't",
    "won't",
    "couldn't",
    "wouldn't",
    'dont',
    'cant',
  };
  static const _boosters = {
    'muy': 1.3,
    'mucho': 1.3,
    'mucha': 1.3,
    'muchísimo': 1.5,
    'super': 1.3,
    'súper': 1.3,
    'tan': 1.2,
    'demasiado': 1.3,
    're': 1.3,
    'bastante': 1.2,
    'very': 1.3,
    'really': 1.3,
    'so': 1.2,
    'extremely': 1.5,
    'too': 1.2,
    'poco': 0.6,
    'algo': 0.7,
    'casi': 0.7,
    'slightly': 0.6,
    'somewhat': 0.7,
  };
  static const _contrast = {'pero', 'aunque', 'but'};

  /// Emojis newer than the lexicon.
  static const _extraEmojis = {
    '🥰': 3.0,
    '🤣': 2.0,
    '🥳': 3.0,
    '🤩': 3.0,
    '🤗': 2.0,
    '🤬': -3.0,
    '🙄': -1.0,
    '😢': -2.0,
    '😡': -3.0,
    '💔': -3.0,
    '🤮': -3.0,
    '🤢': -2.0,
    '😭': -1.0,
  };

  /// A negation affects at most this many following words.
  static const _negationReach = 3;
  static const _negationFactor = -0.75;

  /// Everyday words missing from the Spanish lexicon. Feminine and plural forms are
  /// derived in [_wordWeight].
  static const _extraWords = {
    'gusta': 2.5,
    'gustan': 2.5,
    'gustó': 2.5,
    'gustaría': 1.5,
    'encanta': 3.5,
    'encantan': 3.5,
    'encantó': 3.5,
    'quiero': 1.2,
    'adoro': 3.5,
    'alegría': 3.5,
    'alegra': 3.0,
    'alegro': 3.0,
    'besos': 2.5,
    'beso': 2.5,
    'abrazos': 2.7,
    'felicidad': 3.5,
    'felices': 3.4,
    'mejor': 2.0,
    'mejores': 2.0,
    'buen': 2.5,
    'disfruta': 2.5,
    'disfruté': 2.5,
    'divertido': 3.0,
    'rico': 2.0,
    'logré': 2.5,
    'gané': 2.5,
    'ganamos': 2.5,
    'orgullo': 3.0,
    'orgulloso': 3.0,
    'mal': -2.5,
    'peor': -3.0,
    'peores': -3.0,
    'pésimo': -3.5,
    'duele': -2.8,
    'dolió': -2.8,
    'horror': -3.2,
    'perdí': -2.0,
    'perdimos': -2.0,
    'murió': -3.5,
    'falleció': -3.5,
    'muerto': -3.0,
    'lloro': -2.5,
    'llorando': -2.5,
    'lloré': -2.5,
    'odia': -4.0,
    'rabia': -3.2,
    'coraje': -2.0,
    'enoja': -3.0,
    'enojó': -3.0,
    'molesta': -2.5,
    'preocupa': -2.2,
    'preocupes': -2.2,
    'mentira': -2.5,
    'mentiras': -2.5,
    'mentiroso': -3.0,
    'fea': -2.5,
    'feo': -2.5,
    'roto': -2.0,
    'problema': -2.0,
    'problemas': -2.0,
    'extraño': 0.0,
    'harto': -3.0,
    'decepcionado': -3.0,
    'culpa': -2.0,
    'pena': -1.8,
    'lástima': -2.0,
  };

  /// English entries that in a Spanish chat are other words or names.
  static const _homographs = {
    'pique',
    'alas',
    'victor',
    'jesus',
    'rose',
    'sue',
  };

  static final _inflected = RegExp(r'^(.{3,})(?:a|as|os)$');
  static final _word = RegExp(r"\p{L}[\p{L}\p{M}'’]*", unicode: true);
  static final _token = RegExp(
    r"\p{L}[\p{L}\p{M}'’]*|[.,;:!?¡¿\n]",
    unicode: true,
  );
  static final _laugh = RegExp(
    r'^(?:a?(?:j+[aeiou]+){2,}j*|a?(?:ha){2,}h?|l+o+l+|xd+)$',
  );
  static final _elongated = RegExp(r'(\p{L})\1{2,}', unicode: true);
  static final _letters = RegExp(r'\p{L}', unicode: true);
  static const _punctuation = '.,;:!?¡¿\n';
  static final _url = RegExp(r'https?://\S+|www\.\S+');
  static final _emojiModifiers = RegExp(
    r'[\u{FE0F}\u{1F3FB}-\u{1F3FF}]',
    unicode: true,
  );

  static final Map<String, double> _words = _buildWords();
  static final Map<String, double> _folded = {
    for (final e in _words.entries) _fold(e.key): e.value,
  };
  static final Map<String, double> _emojis = {
    ..._numeric(emojis),
    ..._extraEmojis,
  };
  static final Map<String, double> _emoticons = _numeric(emoticon);
  static final int _longestEmoticon = _emoticons.keys.fold(
    0,
    (longest, e) => math.max(longest, e.length),
  );

  /// First words of the two-word expressions in the lexicon.
  static final Set<String> _phraseStarts = {
    for (final w in _words.keys)
      if (w.contains(' ')) w.substring(0, w.indexOf(' ')),
  };

  static Map<String, double> _numeric(Map<dynamic, num> source) => {
    for (final e in source.entries)
      e.key.toString().toLowerCase(): e.value.toDouble(),
  };

  static Map<String, double> _buildWords() {
    final words = _numeric(en)
      ..removeWhere(
        (word, _) =>
            spanishStopWords.contains(word) || _homographs.contains(word),
      );
    for (final e in _numeric(es).entries) {
      // The Spanish lexicon gives up to ±1 to words without emotion ("si", "mirar").
      words[e.key] = e.value.abs() <= 1 ? 0 : e.value;
    }
    words.addAll(_extraWords);
    // These modify other words: they carry no load themselves.
    words.removeWhere(
      (word, weight) =>
          weight == 0 ||
          _negators.contains(word) ||
          _boosters.containsKey(word) ||
          _contrast.contains(word),
    );
    return words;
  }

  /// People often skip accents in chats. "ñ" is a different letter: keep it.
  static String _fold(String word) {
    const from = 'áéíóúü', to = 'aeiouu';
    final out = StringBuffer();
    for (final char in word.split('')) {
      final i = from.indexOf(char);
      out.write(i < 0 ? char : to[i]);
    }
    return out.toString();
  }

  /// Chats repeat words a lot: each one is looked up once.
  final _weights = <String, double?>{};

  double? _wordWeight(String word) => _weights.containsKey(word)
      ? _weights[word]
      : _weights[word] = _findWeight(word);

  static double? _findWeight(String word) {
    double? look(String w) {
      final exact = _words[w] ?? _folded[_fold(w)];
      if (exact != null) return exact;
      // "furiosa", "malas" -> "furioso", "malo"
      final stem = _inflected.firstMatch(w)?[1];
      if (stem == null) return null;
      final base = _words['${stem}o'] ?? _folded['${_fold(stem)}o'];
      return base != null && base.abs() >= 2 ? base : null;
    }

    return look(word) ??
        // "buenoooo" -> "bueno"; "coool" -> "cool"
        (_elongated.hasMatch(word)
            ? look(word.replaceAllMapped(_elongated, (m) => m[1]!)) ??
                  look(word.replaceAllMapped(_elongated, (m) => m[1]! * 2))
            : null);
  }

  static double? _emojiWeight(String emoji) {
    final base = emoji.replaceAll(_emojiModifiers, '');
    return _emojis[emoji] ??
        _emojis[base] ??
        (base.isEmpty ? null : _emojis[String.fromCharCode(base.runes.first)]);
  }

  /// Letters of Western languages. Chats rarely need more; see [_isUncommon].
  static bool _isLatinLetter(int c) => c < 0x80
      ? (c | 0x20) >= 0x61 && (c | 0x20) <= 0x7A
      : c == 0xAA ||
            c == 0xB5 ||
            c == 0xBA ||
            (c >= 0xC0 && c <= 0x24F && c != 0xD7 && c != 0xF7);

  /// Characters that may be letters or marks outside [_isLatinLetter]. Emoji, joiners
  /// and typographic symbols are not.
  static bool _isUncommon(int c) =>
      c >= 0x250 &&
      !(c >= 0x2000 && c <= 0x2070) &&
      !(c >= 0x2190 && c <= 0x2BFF) &&
      !(c >= 0xD83C && c <= 0xD83E) &&
      !(c >= 0xDC00 && c <= 0xDFFF);

  /// Same result as [_token], which is only used for texts with uncommon characters.
  static List<String> _tokenize(String lower) {
    final tokens = <String>[];
    var start = -1;
    for (var i = 0; i < lower.length; i++) {
      final c = lower.codeUnitAt(i);
      if (_isLatinLetter(c)) {
        if (start < 0) start = i;
        continue;
      }
      if (_isUncommon(c)) {
        return [for (final m in _token.allMatches(lower)) m[0]!];
      }
      if (c == 0x27 && start >= 0) continue; // don't
      if (start >= 0) tokens.add(lower.substring(start, i));
      start = -1;
      switch (c) {
        case 0x2E || 0x2C || 0x3B || 0x3A || 0x21 || 0x3F || 0xA1 || 0xBF || 0x0A:
          tokens.add(String.fromCharCode(c));
      }
    }
    if (start >= 0) tokens.add(lower.substring(start));
    return tokens;
  }

  /// Number of words in [text].
  static int countWords(String text) {
    var words = 0;
    var inside = false;
    for (var i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      if (_isLatinLetter(c)) {
        if (!inside) words++;
        inside = true;
      } else if (_isUncommon(c)) {
        return _word.allMatches(text).length;
      } else if (c != 0x27 && c != 0x2019) {
        inside = false;
      }
    }
    return words;
  }

  /// Looks up the chunks between blanks that are not plain words, such as ":)".
  static void _forEachEmoticon(String lower, void Function(double) add) {
    var start = 0;
    var symbols = false;
    for (var i = 0; i <= lower.length; i++) {
      final c = i < lower.length ? lower.codeUnitAt(i) : 0x20;
      if (c == 0x20 || (c >= 0x09 && c <= 0x0D) || c == 0xA0 || c == 0x202F) {
        if (symbols && i - start > 1 && i - start <= _longestEmoticon) {
          final weight = _emoticons[lower.substring(start, i)];
          if (weight != null) add(weight);
        }
        start = i + 1;
        symbols = false;
      } else if (!_isLatinLetter(c)) {
        symbols = true;
      }
    }
  }

  static bool _hasAsciiLowercase(String text) {
    for (var i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      if (c >= 0x61 && c <= 0x7A) return true;
    }
    return false;
  }

  /// Cheap test that rules out most messages before running [_elongated].
  static bool _hasTriple(String text) {
    for (var i = 2; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      if (c == text.codeUnitAt(i - 1) && c == text.codeUnitAt(i - 2)) {
        return true;
      }
    }
    return false;
  }

  MessageMetrics analyze(String message) {
    final text = message.contains('http') || message.contains('www.')
        ? message.replaceAll(_url, ' ')
        : message;
    final lower = text.toLowerCase().replaceAll('’', "'");

    // What comes before a "but" is halved.
    var p = 0.0, n = 0.0;
    var signal = false;
    void add(double weight) {
      if (weight == 0) return;
      signal = true;
      weight > 0 ? p += weight : n -= weight;
    }

    var negationLeft = 0;
    var boost = 1.0;
    var laughs = 0;
    final tokens = _tokenize(lower);
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      // Fixed expressions first: "te quiero", "buena onda".
      final phrase = i + 1 < tokens.length && _phraseStarts.contains(token)
          ? _words['$token ${tokens[i + 1]}']
          : null;
      if (phrase != null) {
        // "no sirve para nada": in Spanish a second negation reinforces the first.
        final negative =
            _negators.contains(token) || _negators.contains(tokens[i + 1]);
        final flip = negationLeft > 0 && !negative;
        add(phrase * boost * (flip ? _negationFactor : 1));
        negationLeft = 0;
        boost = 1;
        i++;
      } else if (_punctuation.contains(token)) {
        negationLeft = 0; // punctuation closes the clause
        boost = 1;
      } else if ('ajhlx'.contains(token[0]) && _laugh.hasMatch(token)) {
        laughs++;
        add(2.5);
      } else if (_negators.contains(token)) {
        negationLeft = _negationReach;
      } else if (_contrast.contains(token)) {
        p *= 0.5;
        n *= 0.5;
        negationLeft = 0;
      } else if (_boosters.containsKey(token)) {
        boost *= _boosters[token]!;
      } else {
        final weight = _wordWeight(token);
        if (weight != null && weight != 0) {
          add(weight * boost * (negationLeft > 0 ? _negationFactor : 1));
          negationLeft = 0;
          boost = 1;
        } else if (negationLeft > 0) {
          negationLeft--;
        }
      }
    }

    final foundEmojis = EmojiRegex.extract(text);
    for (final emoji in foundEmojis) {
      add(_emojiWeight(emoji) ?? 0);
    }
    _forEachEmoticon(lower, add);

    final shouting =
        !_hasAsciiLowercase(text) &&
        text == text.toUpperCase() &&
        text != text.toLowerCase() &&
        _letters.allMatches(text).length >= 4;

    return MessageMetrics(
      valence: valenceOf(p, n),
      ambivalence: ambivalenceOf(p, n),
      intensity: combineSignals([
        for (var i = math.min(5, '!'.allMatches(text).length); i > 0; i--) 0.2,
        for (var i = math.min(5, foundEmojis.length); i > 0; i--) 0.15,
        if (shouting) 0.5,
        if (_hasTriple(lower) && _elongated.hasMatch(lower)) 0.4,
        if (laughs > 0) 0.3,
      ]),
      hasSignal: signal,
      isQuestion: text.contains('?'),
    );
  }
}
