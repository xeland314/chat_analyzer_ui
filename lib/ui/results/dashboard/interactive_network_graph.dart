import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_force_directed_graph/flutter_force_directed_graph.dart';
import '../../chat/chat_avatar.dart';
import '../../../l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SizeMode { uniform, activity }

class InteractiveNetworkGraph extends StatefulWidget {
  final Map<String, Map<String, int>> replies;

  /// Messages of every participant, including those who never reply.
  final Map<String, int> messageCounts;

  const InteractiveNetworkGraph({
    super.key,
    required this.replies,
    required this.messageCounts,
  });

  @override
  State<InteractiveNetworkGraph> createState() =>
      _InteractiveNetworkGraphState();
}

class _InteractiveNetworkGraphState extends State<InteractiveNetworkGraph> with TickerProviderStateMixin {
  String? _selectedNode;
  late ForceDirectedGraphController<String> _controller;
  final Map<String, Color> _edgeColors = {};

  // Preference key and state for size mode
  static const _prefKeySizeMode = 'network_avatar_size_mode';
  SizeMode _sizeMode = SizeMode.uniform;

  // Radios base por número de mensajes (no escalados por pantalla)
  late Map<String, double> _activityRadii;

  /// Respuestas del par que más se responde.
  late int _maxExchange;

  /// Respuestas entre dos personas, en ambos sentidos.
  int _exchange(String a, String b) =>
      (widget.replies[a]?[b] ?? 0) + (widget.replies[b]?[a] ?? 0);

  @override
  void initState() {
    super.initState();
    _controller = ForceDirectedGraphController();

    // Radio de cada nodo: el área es proporcional a sus mensajes.
    final maxCount = widget.messageCounts.values.fold(1, math.max);
    _activityRadii = widget.messageCounts.map(
      (name, count) => MapEntry(name, 20 + 60 * math.sqrt(count / maxCount)),
    );

    _maxExchange = 1;
    for (final a in widget.replies.keys) {
      for (final b in widget.replies[a]!.keys) {
        _maxExchange = math.max(_maxExchange, _exchange(a, b));
      }
    }

    // Primero los nodos
    for (final participant in widget.messageCounts.keys) {
      _controller.addNode(participant);
    }

    // Después las aristas
    final Set<String> addedEdges = {};
    for (final replier in widget.replies.keys) {
      for (final repliee in widget.replies[replier]!.keys) {
        if (replier == repliee) continue;

        final count = widget.replies[replier]![repliee]!;
        if (count > 0) {
          final key = _getEdgeKey(replier, repliee);
          if (!addedEdges.contains(key)) {
            _controller.addEdgeByData(replier, repliee);
            addedEdges.add(key);
          }
        }
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.needUpdate();
    });

    // Cargar preferencia de modo de tamaño
    _loadSizeMode();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getEdgeKey(String a, String b) {
    return a.compareTo(b) < 0 ? '$a-$b' : '$b-$a';
  }

  Future<void> _loadSizeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getString(_prefKeySizeMode);
    if (!mounted) return;
    setState(() {
      // 'influence' is the name used by older versions.
      if (val == 'activity' || val == 'influence') {
        _sizeMode = SizeMode.activity;
      } else {
        _sizeMode = SizeMode.uniform;
      }
    });
  }

  Future<void> _saveSizeMode(SizeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKeySizeMode, mode == SizeMode.activity ? 'activity' : 'uniform');
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    if (widget.messageCounts.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appLocalizations.interactive_network_graph_title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        // Toggle para elegir modo de tamaño (responsive)
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(appLocalizations.network_size_mode_label),
              ToggleButtons(
                isSelected: [
                  _sizeMode == SizeMode.activity,
                  _sizeMode == SizeMode.uniform,
                ],
                onPressed: (index) {
                  final newMode = index == 0 ? SizeMode.activity : SizeMode.uniform;
                  setState(() {
                    _sizeMode = newMode;
                  });
                  _saveSizeMode(newMode);
                  _controller.needUpdate();
                },
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Text(appLocalizations.network_size_mode_activity),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Text(appLocalizations.network_size_mode_uniform),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(
          height: 600,
          child: ForceDirectedGraphWidget(
            controller: _controller,
            nodesBuilder: (context, participant) {
              final isSelected = participant == _selectedNode;
              // Calcular tamaño mostrado según modo y tamaño de pantalla
              final screenWidth = MediaQuery.of(context).size.width;
              double uniformSize = 20.0;
              if (screenWidth < 360) {
                uniformSize = 16.0;
              } else if (screenWidth > 1000) {
                uniformSize = 24.0;
              }

              final scaleFactor = (screenWidth / 800).clamp(0.7, 1.4);

              final radius = _sizeMode == SizeMode.uniform
                  ? uniformSize
                  : ((_activityRadii[participant] ?? 20.0) * scaleFactor).clamp(10.0, 120.0);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (_selectedNode == participant) {
                      _selectedNode = null;
                      _edgeColors.clear();
                    } else {
                      _selectedNode = participant;
                      _edgeColors.clear();

                      // Iterate edges in internal graph representation
                      for (final edge in _controller.graph.edges) {
                        // Deduce cómo acceder a los extremos del edge; aquí asumo `edge.from` y `edge.to`
                        final from = edge.a.data;
                        final to = edge.b.data;

                        final key = _getEdgeKey(from.toString(), to.toString());
                        if (from == participant || to == participant) {
                          _edgeColors[key] = Colors.teal;
                        } else {
                          _edgeColors[key] = Colors.grey.withValues(alpha: 0.2);
                        }
                      }
                    }
                    _controller.needUpdate();
                  });
                },
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.teal, width: 3)
                          : null,
                    ),
                    child: authorAvatar(participant, radius: radius),
                  ),
                ),
              );
            },
            edgesBuilder: (context, a, b, distance) {
              final key = _getEdgeKey(a, b);
              final color = _edgeColors[key] ?? Colors.grey;
              final strokeWidth = 0.5 + 4.5 * _exchange(a, b) / _maxExchange;

              return Container(
                width: distance,
                height: strokeWidth,
                color: color,
              );
            },
          ),
        ),
      ],
    );
  }
}
