import 'package:flutter/material.dart';
import '../common/time_to_text.dart';
import '../../l10n/app_localizations.dart';
import 'horizontal_bar.dart';

class ResponseTimeChart extends StatelessWidget {
  final Map<String, Duration> responseTimes;

  const ResponseTimeChart({super.key, required this.responseTimes});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    if (responseTimes.isEmpty) return const SizedBox.shrink();

    final entries = responseTimes.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final longest = entries.last.value.inSeconds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appLocalizations.response_time_chart_title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          appLocalizations.response_time_chart_description,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        for (final entry in entries)
          HorizontalBar(
            author: entry.key,
            proportion: longest == 0 ? 0 : entry.value.inSeconds / longest,
            label: entry.value.inMinutes == 0
                ? appLocalizations.response_time_chart_under_a_minute
                : formatDuration(entry.value).replaceAll(' 0s', ''),
          ),
      ],
    );
  }
}
