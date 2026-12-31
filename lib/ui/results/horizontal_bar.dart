import 'package:flutter/material.dart';
import '../chat/chat_avatar.dart';

/// A row with someone's avatar, a proportional bar and its value. The value sits next to
/// the bar so it is readable even when the bar is tiny.
class HorizontalBar extends StatelessWidget {
  final String author;
  final double proportion;
  final String label;

  const HorizontalBar({
    super.key,
    required this.author,
    required this.proportion,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(width: 50, child: authorAvatar(author)),
          const SizedBox(width: 8),
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: proportion.clamp(0.01, 1.0),
              child: Container(
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(width: 90, child: Text(label)),
        ],
      ),
    );
  }
}
