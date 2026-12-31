import 'package:flutter/material.dart';
import '../../src/models/chat_analysis.dart';
import 'dashboard_view.dart';
import '../home/ai_guide_dialog.dart';
import '../exports/export_button.dart';
import '../../l10n/app_localizations.dart';

class AnalysisResultView extends StatelessWidget {
  final ChatAnalysis analysis;
  final double displayCount;
  final Set<String> ignoredWords;
  final GlobalKey _analysisViewKey = GlobalKey();

  AnalysisResultView({
    super.key,
    required this.analysis,
    required this.displayCount,
    required this.ignoredWords,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    return Scaffold(
      body: RepaintBoundary(
        key: _analysisViewKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              DashboardView(
                analysis: analysis,
                displayCount: displayCount,
                ignoredWords: ignoredWords,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: ExportButton(
        repaintBoundaryKey: _analysisViewKey,
        fileName: appLocalizations.analysis_result_view_chat_analysis_report_filename,
        buildData: analysis.toMap,
        onAiSummary: () => showDialog(
          context: context,
          builder: (_) => AiGuideDialog(analysis: analysis),
        ),
      ),
    );
  }
}
