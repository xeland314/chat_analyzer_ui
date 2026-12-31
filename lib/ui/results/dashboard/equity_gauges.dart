import 'package:flutter/material.dart';
import '../../../src/analysis/equity.dart';
import '../../../src/models/chat_participant.dart';
import '../../../l10n/app_localizations.dart';

class EquityGauges extends StatelessWidget {
  final List<ChatParticipant> participants;
  final Map<String, int> starters;

  const EquityGauges({
    super.key,
    required this.participants,
    required this.starters,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final starts = [for (final p in participants) starters[p.name] ?? 0];
    final conversations = starts.fold(0, (a, b) => a + b);

    final gauges = [
      (
        appLocalizations.equity_gauges_messages,
        equity(participants.map((p) => p.messageCount)),
      ),
      (
        appLocalizations.equity_gauges_words,
        equity(participants.map((p) => p.wordCount)),
      ),
      // With few conversations not everyone has had the chance to start one.
      if (conversations >= 3 * participants.length)
        (appLocalizations.equity_gauges_starts, equity(starts)),
    ];
    if (gauges.every((g) => g.$2 == null)) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appLocalizations.equity_gauges_title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        for (final (title, value) in gauges)
          if (value != null) _buildGauge(title, value),
        Text(
          appLocalizations.equity_gauges_description,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildGauge(String title, double value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 20,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: Colors.grey.shade300,
                  color: Color.lerp(Colors.red, Colors.green, value),
                ),
              ),
              const SizedBox(width: 8),
              Text('${(value * 100).toStringAsFixed(0)}%'),
            ],
          ),
        ],
      ),
    );
  }
}
