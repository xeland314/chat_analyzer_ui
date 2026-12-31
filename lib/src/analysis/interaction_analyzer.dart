import 'dart:math' as math;

import '../models/chat_message.dart';

/// Represents a block of conversation, segmented by a time threshold.
class Conversation {
  final List<ChatMessage> messages;

  Conversation({required this.messages});

  DateTime? get startTime =>
      messages.isNotEmpty ? messages.first.dateTime : null;
  DateTime? get endTime => messages.isNotEmpty ? messages.last.dateTime : null;

  Duration get duration {
    if (startTime == null || endTime == null) {
      return Duration.zero;
    }
    return endTime!.difference(startTime!);
  }

  List<String> get participants =>
      messages.map((m) => m.author).toSet().toList();
}

/// Analyzes interactions within a chat, such as conversation segmentation.
class InteractionAnalyzer {
  final List<ChatMessage> _messages;

  // The natural threshold is expensive to calculate, so we cache it.
  double? _naturalThreshold;

  InteractionAnalyzer(List<ChatMessage> messages)
    : _messages = _sorted(messages);

  /// Sorts by time, then by position in the file and in [messages]. `List.sort` is not
  /// stable, and a lost order within the same minute invents or hides replies.
  static List<ChatMessage> _sorted(List<ChatMessage> messages) {
    final indexed = messages.indexed.toList()
      ..sort((a, b) {
        final order = ChatMessage.compareChronologically(a.$2, b.$2);
        return order != 0 ? order : a.$1.compareTo(b.$1);
      });
    return [for (final (_, message) in indexed) message];
  }

  /// Minutes between consecutive messages, in ascending order.
  List<double> _sortedGaps() => [
    for (var i = 1; i < _messages.length; i++)
      _messages[i].dateTime.difference(_messages[i - 1].dateTime).inSeconds /
          60.0,
  ]..sort();

  /// Estimates the pause, in minutes, that separates two conversations.
  ///
  /// Looks for the cut that best splits the gaps into "short" and "long" (Otsu's method
  /// on a logarithmic scale) and keeps it between 15 minutes and 12 hours. It is a
  /// heuristic: no formula can prove where a conversation ends. A fixed percentile, on
  /// the other hand, is provably circular: it always calls the same share of the gaps
  /// "breaks" (see `percentile_is_circular` in `formal/`).
  double estimateNaturalThreshold() =>
      _naturalThreshold ??= _otsuThreshold(_sortedGaps());

  static double _otsuThreshold(List<double> gaps) {
    const fallback = 60.0;
    final logs = [for (final g in gaps) math.log(1 + g)];
    final total = logs.fold(0.0, (a, b) => a + b);
    var below = 0.0, bestVariance = 0.0;
    double? best;
    for (var i = 1; i < logs.length; i++) {
      below += logs[i - 1];
      if (logs[i] == logs[i - 1]) continue;
      final difference = below / i - (total - below) / (logs.length - i);
      final variance = i * (logs.length - i) * difference * difference;
      if (variance > bestVariance) {
        bestVariance = variance;
        best = math.exp((logs[i - 1] + logs[i]) / 2) - 1;
      }
    }
    return best?.clamp(15.0, 720.0) ?? fallback;
  }

  /// Segments the chat into a list of [Conversation] objects based on an inactivity threshold.
  ///
  /// If [thresholdInMinutes] is not provided, the `estimateNaturalThreshold` is used automatically.
  List<Conversation> segmentConversations({double? thresholdInMinutes}) {
    final threshold = thresholdInMinutes ?? estimateNaturalThreshold();
    final thresholdDuration = Duration(
      microseconds: (threshold * 60 * 1000 * 1000).round(),
    );

    if (_messages.isEmpty) return [];

    final conversations = <Conversation>[];
    var currentConversationMessages = <ChatMessage>[];

    for (final message in _messages) {
      if (currentConversationMessages.isEmpty) {
        currentConversationMessages.add(message);
        continue;
      }

      final lastMessageTime = currentConversationMessages.last.dateTime;
      final gap = message.dateTime.difference(lastMessageTime);

      if (gap > thresholdDuration) {
        // Close current conversation and start a new one.
        conversations.add(
          Conversation(messages: List.from(currentConversationMessages)),
        );
        currentConversationMessages = [message]; // Start new one.
      } else {
        currentConversationMessages.add(message);
      }
    }

    // Add the last conversation to the list.
    if (currentConversationMessages.isNotEmpty) {
      conversations.add(
        Conversation(messages: List.from(currentConversationMessages)),
      );
    }

    return conversations;
  }

  /// Calculates a map of participant names to the number of conversations they started.
  Map<String, int> calculateConversationStarters(
    List<Conversation> conversations,
  ) {
    final starters = <String, int>{};
    for (final conv in conversations) {
      if (conv.messages.isNotEmpty) {
        final starterName = conv.messages.first.author;
        starters[starterName] = (starters[starterName] ?? 0) + 1;
      }
    }
    return starters;
  }

  /// Calculates a map of participant names to the number of conversations they ended.
  Map<String, int> calculateConversationEnders(
    List<Conversation> conversations,
  ) {
    final enders = <String, int>{};
    for (final conv in conversations) {
      if (conv.messages.isNotEmpty) {
        final enderName = conv.messages.last.author;
        enders[enderName] = (enders[enderName] ?? 0) + 1;
      }
    }
    return enders;
  }

  /// Calculates who replies to whom, how long replies take and how often each person's
  /// turns get a reply.
  ///
  /// A reply is a change of author within a conversation. Consecutive messages by the
  /// same person are a single turn, not replies to themselves.
  InteractionMetrics calculateInteractionMetrics({double? thresholdInMinutes}) {
    final whoRepliesToWhom = <String, Map<String, int>>{};
    final responseTimes = <String, List<Duration>>{};
    final turns = <String, int>{};
    final answered = <String, int>{};
    void count(Map<String, int> map, String key) =>
        map[key] = (map[key] ?? 0) + 1;

    for (final conversation in segmentConversations(
      thresholdInMinutes: thresholdInMinutes,
    )) {
      ChatMessage? previous;
      for (final current in conversation.messages) {
        if (previous == null) {
          count(turns, current.author);
        } else if (previous.author != current.author) {
          count(turns, current.author);
          count(answered, previous.author);
          count(
            whoRepliesToWhom.putIfAbsent(current.author, () => {}),
            previous.author,
          );
          responseTimes
              .putIfAbsent(current.author, () => [])
              .add(current.dateTime.difference(previous.dateTime));
        }
        previous = current;
      }
    }

    return InteractionMetrics(
      whoRepliesToWhom: whoRepliesToWhom,
      medianResponseTime: responseTimes.map(
        (author, times) => MapEntry(author, _median(times)),
      ),
      replyRates: {
        for (final MapEntry(key: author, value: n) in turns.entries)
          author: ReplyRate(turns: n, answered: answered[author] ?? 0),
      },
    );
  }

  /// If more than half of the values are at most c, so is the median (`median_le` in
  /// `formal/`). A mean does not hold that: one reply after hours spoils it.
  static Duration _median(List<Duration> values) =>
      (values..sort())[values.length ~/ 2];
}

class InteractionMetrics {
  /// replier -> replied person -> times.
  final Map<String, Map<String, int>> whoRepliesToWhom;
  final Map<String, Duration> medianResponseTime;
  final Map<String, ReplyRate> replyRates;

  const InteractionMetrics({
    required this.whoRepliesToWhom,
    required this.medianResponseTime,
    required this.replyRates,
  });
}

/// How many of someone's turns were followed by another person.
class ReplyRate {
  final int turns;
  final int answered;

  const ReplyRate({required this.turns, required this.answered});

  double get rate => turns == 0 ? 0 : answered / turns;

  /// Used for ranking, so that one lucky turn does not beat a hundred.
  double get smoothed => (answered + 1) / (turns + 2);
}
