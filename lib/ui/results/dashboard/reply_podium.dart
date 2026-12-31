import 'package:flutter/material.dart';
import '../../../src/analysis/interaction_analyzer.dart';
import '../../chat/chat_avatar.dart';
import '../../../l10n/app_localizations.dart';

class ReplyPodium extends StatelessWidget {
  final Map<String, ReplyRate> replyRates;

  const ReplyPodium({super.key, required this.replyRates});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (replyRates.length < 2) return const SizedBox.shrink();
    final top = replyRates.entries.toList()
      ..sort((a, b) => b.value.smoothed.compareTo(a.value.smoothed));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.reply_podium_title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          loc.reply_podium_description,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildPodiumStep(loc, top[1], 2, 100),
            _buildPodiumStep(loc, top[0], 1, 120),
            if (top.length > 2) _buildPodiumStep(loc, top[2], 3, 80),
          ],
        ),
      ],
    );
  }

  Widget _buildPodiumStep(
    AppLocalizations loc,
    MapEntry<String, ReplyRate> entry,
    int rank,
    double height,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            rank.toString(),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          authorAvatar(entry.key),
          const SizedBox(height: 4),
          Text(
            loc.reply_podium_value(
              (entry.value.rate * 100).toStringAsFixed(0),
              entry.value.turns.toString(),
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          Container(
            height: height,
            width: 60,
            color: Colors.teal.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}
