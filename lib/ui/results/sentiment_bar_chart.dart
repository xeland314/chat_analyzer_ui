import 'package:flutter/material.dart';
import 'chart_legend_item.dart';
import '../../l10n/app_localizations.dart';

class SentimentBarChart extends StatelessWidget {
  final Map<String, int> sentimentData;

  const SentimentBarChart({super.key, required this.sentimentData});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final total = sentimentData.values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    final segments = [
      (
        sentimentData['Positive'] ?? 0,
        Colors.green,
        loc.sentiment_bar_chart_positive_tooltip,
        loc.sentiment_bar_chart_positive_legend,
      ),
      (
        sentimentData['Negative'] ?? 0,
        Colors.red,
        loc.sentiment_bar_chart_negative_tooltip,
        loc.sentiment_bar_chart_negative_legend,
      ),
      (
        sentimentData['Neutral'] ?? 0,
        Colors.grey,
        loc.sentiment_bar_chart_neutral_tooltip,
        loc.sentiment_bar_chart_neutral_legend,
      ),
      (
        sentimentData['NoSignal'] ?? 0,
        Colors.blueGrey.shade200,
        loc.sentiment_bar_chart_no_signal_tooltip,
        loc.sentiment_bar_chart_no_signal_legend,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.sentiment_bar_chart_title,
          style: Theme.of(context).textTheme.titleLarge,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 30,
            child: Row(
              children: [
                for (final (count, color, tooltip, _) in segments)
                  if (count > 0)
                    Expanded(
                      flex: count,
                      child: Tooltip(
                        message: tooltip(
                          (count / total * 100).toStringAsFixed(2),
                        ),
                        child: Container(
                          color: color,
                          alignment: Alignment.center,
                          child: count / total > 0.1
                              ? Text(
                                  '${(count / total * 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < segments.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                for (final (count, color, _, legend)
                    in segments.skip(i).take(2))
                  Expanded(
                    child: ChartLegendItem(color, legend(count.toString())),
                  ),
              ],
            ),
          ),
        Text(
          loc.sentiment_bar_chart_description,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
