import 'package:flutter/material.dart';
import '../../src/models/chat_participant.dart';
import '../../l10n/app_localizations.dart';

/// How someone writes, in measures that do not depend on how much they write.
class WritingStyleView extends StatelessWidget {
  final WritingStyle style;

  const WritingStyleView({super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final vocabulary = style.vocabulary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.writing_style_title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        _row(
          loc.writing_style_words_per_message,
          style.wordsPerMessage.toStringAsFixed(1),
        ),
        if (vocabulary != null)
          _row(
            loc.writing_style_vocabulary,
            vocabulary.toStringAsFixed(0),
            vocabulary / 50,
          ),
        _share(loc.writing_style_questions, style.questionShare),
        _share(loc.writing_style_intensity, style.intensity),
        _share(loc.writing_style_ambivalence, style.ambivalence),
      ],
    );
  }

  Widget _share(String label, double value) =>
      _row(label, '${(value * 100).toStringAsFixed(0)}%', value);

  Widget _row(String label, String value, [double? proportion]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              const SizedBox(width: 8),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          if (proportion != null) ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: proportion,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
              color: Colors.teal,
              backgroundColor: Colors.grey.shade300,
            ),
          ],
        ],
      ),
    );
  }
}
