import '../analysis/message_metrics.dart';

class ChatMessage {
  final String author;
  final String content;
  final DateTime dateTime;

  /// Position in the exported file. WhatsApp only stores minutes, so this is the only
  /// way to know the order of messages sent within the same minute.
  final int index;
  final MessageMetrics metrics;

  /// Valence of the message; see [MessageMetrics.valence].
  final double sentimentScore;

  ChatMessage({
    required this.author,
    required this.content,
    required this.dateTime,
    required this.sentimentScore,
    this.index = 0,
    MessageMetrics? metrics,
  }) : metrics =
           metrics ??
           MessageMetrics(
             valence: sentimentScore,
             hasSignal: sentimentScore != 0,
           );

  static int compareChronologically(ChatMessage a, ChatMessage b) {
    final byTime = a.dateTime.compareTo(b.dateTime);
    return byTime != 0 ? byTime : a.index.compareTo(b.index);
  }

  Map<String, dynamic> toMap() => {
    'author': author,
    'content': content,
    'dateTime': dateTime.toIso8601String(),
    'sentimentScore': sentimentScore,
    'hasSentimentSignal': metrics.hasSignal,
    'ambivalence': metrics.ambivalence,
    'intensity': metrics.intensity,
    'isQuestion': metrics.isQuestion,
  };

  String toJson() => toMap().toString();
}
