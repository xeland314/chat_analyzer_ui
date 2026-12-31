import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../src/models/chat_analysis.dart';
import '../../l10n/app_localizations.dart';

class AiGuideDialog extends StatefulWidget {
  final ChatAnalysis analysis;

  const AiGuideDialog({super.key, required this.analysis});

  @override
  State<AiGuideDialog> createState() => _AiGuideDialogState();
}

class _AiGuideDialogState extends State<AiGuideDialog> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildCompactSummary() {
    final participants = widget.analysis.participants.map((p) {
      return {
        'name': p.name,
        'messageCount': p.messageCount,
        'multimediaCount': p.multimediaCount,
        'peak_hour': p.messageCountByHour.entries.isEmpty
            ? 0
            : p.messageCountByHour.entries.reduce((a, b) => a.value >= b.value ? a : b).key,
        'messages_by_hour': List<int>.generate(24, (i) => (p.messageCountByHour[i] ?? 0).toInt()),
        'style': p.style?.toMap(),
        'top_words': p.getMostCommonWords(10).map((e) => [e.key, e.value]).toList(),
        'top_emojis': p.getMostCommonEmojis(5).map((e) => [e.key, e.value]).toList(),
      };
    }).toList();

    final totalMessages = widget.analysis.allMessagesChronological.length;

    final globalWordFreq = <String, int>{};
    for (final p in widget.analysis.participants) {
      p.wordFrequency.forEach((k, v) => globalWordFreq[k] = (globalWordFreq[k] ?? 0) + (v).toInt());
    }
    final topWords = globalWordFreq.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final topWordsList = topWords.take(10).map((e) => [e.key, e.value]).toList();

    final globalEmojiFreq = <String, int>{};
    for (final p in widget.analysis.participants) {
      p.emojiFrequency.forEach((k, v) => globalEmojiFreq[k] = (globalEmojiFreq[k] ?? 0) + (v).toInt());
    }
    final topEmojis = globalEmojiFreq.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final topEmojisList = topEmojis.take(10).map((e) => [e.key, e.value]).toList();

    final sentimentAgg = <String, int>{'positive': 0, 'negative': 0, 'neutral': 0, 'no_signal': 0};
    for (final p in widget.analysis.participants) {
      final s = p.sentimentAnalysis;
      sentimentAgg['positive'] = sentimentAgg['positive']! + ((s['Positive'] ?? 0) as num).toInt();
      sentimentAgg['negative'] = sentimentAgg['negative']! + ((s['Negative'] ?? 0) as num).toInt();
      sentimentAgg['neutral'] = sentimentAgg['neutral']! + ((s['Neutral'] ?? 0) as num).toInt();
      sentimentAgg['no_signal'] = sentimentAgg['no_signal']! + (s['NoSignal'] ?? 0);
    }

    return {
      'total_messages': totalMessages,
      'participants': participants,
      'summary': {
        'top_words': topWordsList,
        'top_emojis': topEmojisList,
        'sentiment': sentimentAgg,
      }
    };
  }

  Future<void> _copy(String text, String confirmation) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(SnackBar(content: Text(confirmation)));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    // Constrain height so content can scroll on small screens
    final maxHeight = MediaQuery.of(context).size.height * 0.75;

    final prompts = [
      (loc.ai_prompt_summary_title, loc.ai_prompt_summary_text),
      (loc.ai_prompt_topics_title, loc.ai_prompt_topics_text),
      (loc.ai_prompt_dynamics_title, loc.ai_prompt_dynamics_text),
    ];

    return AlertDialog(
      title: Text(loc.ai_summary_title),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 560),
        child: Scrollbar(
          controller: _scrollController,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc.ai_summary_description),
                const SizedBox(height: 16),
                Text(loc.ai_summary_prompts_title, style: textTheme.titleSmall),
                for (final (title, text) in prompts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(title),
                    subtitle: Text(text),
                    trailing: IconButton(
                      tooltip: loc.ai_summary_copy_prompt,
                      icon: const Icon(Icons.copy),
                      onPressed: () => _copy(text, loc.ai_summary_prompt_copied),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(loc.disclaimer_modal_privacy_notice_close_button),
        ),
        FilledButton.icon(
          onPressed: () => _copy(
            const JsonEncoder.withIndent('  ').convert(_buildCompactSummary()),
            loc.ai_summary_copied,
          ),
          icon: const Icon(Icons.copy_all),
          label: Text(loc.ai_summary_copy_button),
        ),
      ],
    );
  }
}
