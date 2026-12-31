import '../analysis/emoji_regex.dart';
import '../analysis/message_metrics.dart';
import '../analysis/stopwords.dart';
import 'chat_message.dart';

/// Aspects of how someone writes, independent of how much they write.
class WritingStyle {
  final double wordsPerMessage;

  /// Share of messages that ask something, 0 to 1.
  final double questionShare;

  /// Mean expressive energy, 0 to 1.
  final double intensity;

  /// Mean mix of positive and negative load among messages with signal, 0 to 1.
  final double ambivalence;

  /// Expected different words in 50 of theirs (common words excluded), 0 to 50.
  final double? vocabulary;

  const WritingStyle({
    required this.wordsPerMessage,
    required this.questionShare,
    required this.intensity,
    required this.ambivalence,
    required this.vocabulary,
  });

  Map<String, dynamic> toMap() => {
    'wordsPerMessage': wordsPerMessage,
    'questionShare': questionShare,
    'intensity': intensity,
    'ambivalence': ambivalence,
    'distinctWordsPer50': vocabulary,
  };
}

class ChatParticipant {
  final String name;
  final List<ChatMessage> messages;

  // Cache para evitar recalcular
  Map<String, int>? _wordFrequency;
  Map<String, int>? _emojiFrequency;
  int? _multimediaCount;
  Map<String, int>? _sentimentAnalysis;
  Map<DateTime, List<ChatMessage>>? _messagesByDate;
  Map<DateTime, int>? _messageCountPerDay;
  Map<int, int>? _messageCountByHour;
  Map<DateTime, double>? _sentimentScorePerDay;

  ChatParticipant({required this.name, List<ChatMessage>? messages})
    : messages = messages ?? [];

  int get messageCount => messages.length;

  Map<DateTime, List<ChatMessage>> get messagesByDate {
    if (_messagesByDate != null) return _messagesByDate!;

    final groupedMessages = <DateTime, List<ChatMessage>>{};
    // Creating local dates is slow, and consecutive messages usually share the day.
    DateTime? day;
    var sameDay = <ChatMessage>[];
    for (final message in messages) {
      final time = message.dateTime;
      if (day == null ||
          time.day != day.day ||
          time.month != day.month ||
          time.year != day.year) {
        day = DateTime(time.year, time.month, time.day);
        sameDay = groupedMessages.putIfAbsent(day, () => []);
      }
      sameDay.add(message);
    }
    _messagesByDate = groupedMessages;
    return groupedMessages;
  }

  Map<DateTime, int> get messageCountPerDay {
    if (_messageCountPerDay != null) return _messageCountPerDay!;
    _messageCountPerDay = messagesByDate.map(
      (date, messages) => MapEntry(date, messages.length),
    );
    return _messageCountPerDay!;
  }

  Map<int, int> get messageCountByHour {
    if (_messageCountByHour != null) return _messageCountByHour!;
    final counts = <int, int>{};
    for (final message in messages) {
      final hour = message.dateTime.hour;
      counts[hour] = (counts[hour] ?? 0) + 1;
    }
    _messageCountByHour = counts;
    return counts;
  }

  /// Mean valence of each day, only over messages with emotional signal. Days without
  /// any are left out: they are unknown, not neutral.
  Map<DateTime, double> get sentimentScorePerDay {
    if (_sentimentScorePerDay != null) return _sentimentScorePerDay!;
    final dailyScores = <DateTime, double>{};
    messagesByDate.forEach((date, messagesOnDay) {
      final scores = [
        for (final m in messagesOnDay)
          if (m.metrics.hasSignal) m.metrics.valence,
      ];
      if (scores.isNotEmpty) dailyScores[date] = _mean(scores);
    });
    _sentimentScorePerDay = dailyScores;
    return dailyScores;
  }

  static double _mean(Iterable<double> values) =>
      values.isEmpty ? 0 : values.reduce((a, b) => a + b) / values.length;

  static bool _isMedia(ChatMessage message) =>
      mediaOmittedWords.contains(message.content.trim().toLowerCase());

  late final Iterable<ChatMessage> _textMessages = messages
      .where((m) => !_isMedia(m))
      .toList();

  /// Total words written, media excluded.
  late final int wordCount = _textMessages.fold(
    0,
    (sum, m) => sum + MessageAnalyzer.countWords(m.content),
  );

  /// How this person writes. Everything is an average or a share, so it does not depend
  /// on how much they write. Null without text messages.
  late final WritingStyle? style = _textMessages.isEmpty
      ? null
      : WritingStyle(
          wordsPerMessage: wordCount / _textMessages.length,
          questionShare:
              _textMessages.where((m) => m.metrics.isQuestion).length /
              _textMessages.length,
          intensity: _mean(_textMessages.map((m) => m.metrics.intensity)),
          ambivalence: _mean(
            _textMessages
                .where((m) => m.metrics.hasSignal)
                .map((m) => m.metrics.ambivalence),
          ),
          vocabulary: expectedDistinctWords(wordFrequency.values),
        );

  int get multimediaCount {
    if (_multimediaCount != null) return _multimediaCount!;

    int count = 0;
    for (final message in messages) {
      if (_isMedia(message)) {
        count++;
      }
    }
    _multimediaCount = count;
    return count;
  }

  /// Text messages by sentiment. `NoSignal` counts those without any known emotional
  /// word, which must not be read as neutral. Media is not counted.
  Map<String, int> get sentimentAnalysis {
    if (_sentimentAnalysis != null) return _sentimentAnalysis!;

    final analysis = {'Positive': 0, 'Negative': 0, 'Neutral': 0, 'NoSignal': 0};
    for (final message in _textMessages) {
      final key = !message.metrics.hasSignal
          ? 'NoSignal'
          : switch (valenceSign(message.metrics.valence)) {
              1 => 'Positive',
              -1 => 'Negative',
              _ => 'Neutral',
            };
      analysis[key] = analysis[key]! + 1;
    }
    _sentimentAnalysis = analysis;
    return analysis;
  }

  static final _blanks = RegExp(r'\s+');
  static final _notWord = RegExp(r'[^\w\sáéíóúüñ]');
  static final _startsWithLetter = RegExp(r'^[a-záéíóúüñ]');

  /// The word in [chunk] without punctuation, or null for stopwords and non-words.
  static String? _cleanWord(String chunk) {
    final word = chunk.replaceAll(_notWord, '');
    return _startsWithLetter.hasMatch(word) && !stopwords.contains(word)
        ? word
        : null;
  }

  /// Devuelve un mapa con la frecuencia de cada palabra usada por el participante.
  Map<String, int> get wordFrequency {
    if (_wordFrequency != null) return _wordFrequency!;

    final frequency = <String, int>{};
    // Each different chunk ("¡Hola,") is cleaned only once; null if it does not count.
    final cleaned = <String, String?>{};
    for (final message in _textMessages) {
      for (final chunk in message.content.toLowerCase().split(_blanks)) {
        final word = cleaned.containsKey(chunk)
            ? cleaned[chunk]
            : cleaned[chunk] = _cleanWord(chunk);
        if (word != null) frequency[word] = (frequency[word] ?? 0) + 1;
      }
    }
    _wordFrequency = frequency;
    return frequency;
  }

  /// Devuelve un mapa con la frecuencia de cada emoji usado por el participante.
  Map<String, int> get emojiFrequency {
    if (_emojiFrequency != null) return _emojiFrequency!;

    final frequency = <String, int>{};
    for (final message in messages) {
      // Usa el paquete emoji_extension para extraer emojis de forma fiable.
      final emojis = EmojiRegex.extract(message.content);
      for (final emoji in emojis) {
        frequency[emoji] = (frequency[emoji] ?? 0) + 1;
      }
    }
    _emojiFrequency = frequency;
    return frequency;
  }

  /// Devuelve una lista con las [count] palabras más comunes.
  List<MapEntry<String, int>> getMostCommonWords(int count) {
    final sortedWords = wordFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedWords.take(count).toList();
  }

  /// Devuelve una lista con los [count] emojis más comunes.
  List<MapEntry<String, int>> getMostCommonEmojis(int count) {
    final sortedEmojis = emojiFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedEmojis.take(count).toList();
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'messageCount': messageCount,
        'multimediaCount': multimediaCount,
        'messages': messages.map((m) => m.toMap()).toList(),
        'wordFrequency': wordFrequency,
        'emojiFrequency': emojiFrequency,
        'sentimentAnalysis': sentimentAnalysis,
        'style': style?.toMap(),
        // Activity by hour: array of 24 integers, index = hour (0-23)
        'messages_by_hour': List<int>.generate(24, (i) => messageCountByHour[i] ?? 0),
        // Peak hour (0-23) where the participant sent the most messages
        'peak_hour': (() {
          if (messageCountByHour.isEmpty) return 0;
          int maxHour = 0;
          int maxCount = -1;
          messageCountByHour.forEach((hour, cnt) {
            if (cnt > maxCount) {
              maxCount = cnt;
              maxHour = hour;
            }
          });
          return maxHour;
        })(),
      };
}
