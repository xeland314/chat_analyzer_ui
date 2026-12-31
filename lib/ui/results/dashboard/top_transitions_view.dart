import 'package:flutter/material.dart';
import '../../chat/chat_avatar.dart';
import '../../../l10n/app_localizations.dart';

/// Most frequent "who replies to whom" pairs, by number of replies. Ordering by share
/// would put someone with a single reply (100%) above everyone else.
class TopTransitionsView extends StatefulWidget {
  final Map<String, Map<String, int>> replies;

  const TopTransitionsView({super.key, required this.replies});

  @override
  State<TopTransitionsView> createState() => _TopTransitionsViewState();
}

class _TopTransitionsViewState extends State<TopTransitionsView> {
  int _topCount = 3;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final transitions = [
      for (final MapEntry(key: from, value: targets) in widget.replies.entries)
        for (final MapEntry(key: to, value: count) in targets.entries)
          (
            from: from,
            to: to,
            count: count,
            share: count / targets.values.reduce((a, b) => a + b),
          ),
    ]..sort((a, b) => b.count.compareTo(a.count));
    if (transitions.isEmpty) return const SizedBox.shrink();
    final topCount = _topCount.clamp(1, transitions.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appLocalizations.top_transitions_view_title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (transitions.length > 3) ...[
          Text(
            appLocalizations.top_transitions_view_description(
              transitions.length.toString(),
              topCount.toString(),
            ),
          ),
          Slider(
            value: topCount.toDouble(),
            min: 1,
            max: transitions.length.toDouble(),
            divisions: transitions.length - 1,
            label: topCount.toString(),
            onChanged: (value) => setState(() => _topCount = value.round()),
          ),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                for (final (i, t) in transitions.take(topCount).indexed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Text('${i + 1}. '),
                        authorAvatar(t.from),
                        const Text(' → '),
                        authorAvatar(t.to),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            appLocalizations.top_transitions_view_value(
                              t.count.toString(),
                              (t.share * 100).toStringAsFixed(0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
