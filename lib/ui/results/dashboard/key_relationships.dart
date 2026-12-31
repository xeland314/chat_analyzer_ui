import 'package:flutter/material.dart';
import '../../chat/chat_avatar.dart';
import '../../../l10n/app_localizations.dart';

/// Pairs that stand out by how balanced their replies are. Only for groups: between two
/// people replies alternate, so the balance is guaranteed and says nothing
/// (`two_person_reciprocity` in `formal/`).
class KeyRelationships extends StatelessWidget {
  final Map<String, Map<String, int>> replies;

  const KeyRelationships({super.key, required this.replies});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    final relationships = _calculateKeyRelationships(appLocalizations);
    if (relationships.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appLocalizations.key_relationships_title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        ...relationships.map((rel) => _buildRelationshipCard(rel, appLocalizations)),
      ],
    );
  }

  List<_Relationship> _calculateKeyRelationships(AppLocalizations appLocalizations) {
    final relationships = <_Relationship>[];
    final participants = {
      ...replies.keys,
      for (final targets in replies.values) ...targets.keys,
    }.toList();
    if (participants.length < 3) return relationships;

    for (int i = 0; i < participants.length; i++) {
      for (int j = i + 1; j < participants.length; j++) {
        final p1 = participants[i];
        final p2 = participants[j];

        final p1ToP2 = replies[p1]?[p2] ?? 0;
        final p2ToP1 = replies[p2]?[p1] ?? 0;

        if (p1ToP2 == 0 && p2ToP1 == 0) continue;

        final total = p1ToP2 + p2ToP1;
        final reciprocity = (p1ToP2 < p2ToP1 ? p1ToP2 : p2ToP1) / (p1ToP2 > p2ToP1 ? p1ToP2 : p2ToP1);

        if (reciprocity > 0.8 && total > 10) {
          relationships.add(_Relationship(p1, p2, appLocalizations.key_relationships_strong_pair, reciprocity));
        } else if (reciprocity < 0.2 && total > 10) {
          // The one who replies the most goes first, so the arrow shows the direction.
          final (from, to) = p1ToP2 > p2ToP1 ? (p1, p2) : (p2, p1);
          relationships.add(
            _Relationship(
              from,
              to,
              appLocalizations.key_relationships_monologue,
              reciprocity,
              oneWay: true,
            ),
          );
        }
      }
    }

    return relationships;
  }

  Widget _buildRelationshipCard(_Relationship relationship, AppLocalizations appLocalizations) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                authorAvatar(relationship.p1),
                Icon(relationship.oneWay ? Icons.arrow_forward : Icons.sync_alt),
                authorAvatar(relationship.p2),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                relationship.type,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                appLocalizations.key_relationships_reciprocity(relationship.reciprocity.toStringAsFixed(2)),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Relationship {
  final String p1;
  final String p2;
  final String type;
  final double reciprocity;
  final bool oneWay;

  _Relationship(
    this.p1,
    this.p2,
    this.type,
    this.reciprocity, {
    this.oneWay = false,
  });
}
