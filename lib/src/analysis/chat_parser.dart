import '../models/chat_analysis.dart';
import '../models/chat_message.dart';
import '../models/chat_participant.dart';
import 'chat_scanner.dart';
import 'message_metrics.dart';
import 'stopwords.dart';

/// Turns an exported WhatsApp chat into a [ChatAnalysis].
class ChatParserOptimized {
  final _analyzer = MessageAnalyzer();

  ChatAnalysis parse(String content) {
    final participants = <String, ChatParticipant>{};
    for (final (index, message) in ChatScanner.scan(content).indexed) {
      final metrics = mediaOmittedWords.contains(message.content.toLowerCase())
          ? MessageMetrics.none
          : _analyzer.analyze(message.content);
      participants
          .putIfAbsent(
            message.author,
            () => ChatParticipant(name: message.author),
          )
          .messages
          .add(
            ChatMessage(
              author: message.author,
              content: message.content,
              dateTime: message.dateTime,
              sentimentScore: metrics.valence,
              metrics: metrics,
              index: index,
            ),
          );
    }
    return ChatAnalysis(participants: participants.values.toList());
  }
}
