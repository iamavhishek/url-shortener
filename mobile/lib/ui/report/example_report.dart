import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/report.dart';
import '../../state/report/report_bloc.dart';
import '../../state/report/report_event.dart';
import '../../state/report/report_state.dart';
import '../kit/section.dart';
import '../kit/skeleton.dart';
import '../theme.dart';
import 'breakdown.dart';
import 'clicks_panel.dart';

/// A report made from sample data.
class ExampleReport extends StatelessWidget {
  const ExampleReport({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ReportBloc(null)..add(const ReportEvent.load()),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Section(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 32, gutter, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.styles.title),
                const SizedBox(height: 6),
                Text(text, style: context.styles.bodyMuted),
                const SampleBadge(),
              ],
            ),
          ),
        ),
        BlocBuilder<ReportBloc, ReportState>(
          builder: (context, state) => state.report == null
              ? const BoneReport()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClicksPanel(
                      state: state,
                      lifetime: state.report!.total,
                      tools: false,
                    ),
                    Breakdown(
                      report: state.report!,
                      options: const [
                        BreakdownKey.referrers,
                        BreakdownKey.devices,
                        BreakdownKey.browsers,
                      ],
                    ),
                  ],
                ),
        ),
      ],
    ),
  );
}
