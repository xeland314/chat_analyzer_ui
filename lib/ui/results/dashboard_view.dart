import 'package:flutter/material.dart';
import '../../src/models/chat_analysis.dart';
import 'dashboard/equity_gauges.dart';
import 'dashboard/reply_podium.dart';
import 'dashboard/key_relationships.dart';
import 'dashboard/top_transitions_view.dart';
import 'dashboard/interactive_network_graph.dart';
import 'response_time_chart.dart';
import 'starters_enders_view.dart';
import 'participant_stats_view.dart';
import '../common/time_to_text.dart';
import '../../l10n/app_localizations.dart';

class DashboardView extends StatelessWidget {
  final ChatAnalysis analysis;
  final double displayCount;
  final Set<String> ignoredWords;

  const DashboardView({
    super.key,
    required this.analysis,
    required this.displayCount,
    required this.ignoredWords,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final metrics = analysis.interactionAnalyzer.calculateInteractionMetrics();
    final replies = metrics.whoRepliesToWhom;
    final conversations = analysis.interactionAnalyzer.segmentConversations();
    final starters = analysis.interactionAnalyzer.calculateConversationStarters(
      conversations,
    );
    final enders = analysis.interactionAnalyzer.calculateConversationEnders(
      conversations,
    );
    final threshold = Duration(
      minutes: analysis.interactionAnalyzer.estimateNaturalThreshold().round(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(appLocalizations.dashboard_view_title, style: Theme.of(context).textTheme.headlineSmall),
        const Divider(),
        Text(
          appLocalizations.conversations_summary(
            conversations.length.toString(),
            formatDuration(threshold).replaceAll(' 0s', ''),
          ),
        ),
        const SizedBox(height: 16),
        InteractiveNetworkGraph(
          replies: replies,
          messageCounts: {
            for (final p in analysis.participants) p.name: p.messageCount,
          },
        ),
        ...analysis.participants.map(
          (p) => ParticipantStatsView(
            participant: p,
            displayCount: displayCount.round(),
            ignoredWords: ignoredWords,
          ),
        ),
        const SizedBox(height: 24),
        EquityGauges(participants: analysis.participants, starters: starters),
        const SizedBox(height: 24),
        StartersEndersView(starters: starters, enders: enders),
        const SizedBox(height: 24),
        ResponseTimeChart(responseTimes: metrics.medianResponseTime),
        const SizedBox(height: 24),
        ReplyPodium(replyRates: metrics.replyRates),
        const SizedBox(height: 24),
        KeyRelationships(replies: replies),
        const SizedBox(height: 24),
        TopTransitionsView(replies: replies),
      ],
    );
  }
}
