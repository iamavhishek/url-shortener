import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/format.dart';
import '../core/server.dart';
import '../models/report.dart';
import '../state/report/report_bloc.dart';
import '../state/report/report_event.dart';
import '../state/report/report_state.dart';
import 'report/spark.dart';
import 'theme.dart';

const _code = 'summer-sale';
const _artHeight = 190.0;

typedef _Slide = ({String title, String text, Widget art});

/// What an account offers, one thing at a time, below the login form.
class FeatureSlider extends StatelessWidget {
  const FeatureSlider({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ReportBloc(null, code: _code)..add(const ReportEvent.load()),
    child: BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) => state.report == null
          ? const SizedBox()
          : _Slider(_slides(context, state.report!)),
    ),
  );
}

List<_Slide> _slides(BuildContext context, Report report) => [
  (
    title: 'See every click',
    text: 'Clicks per day, where people come from and what they use.',
    art: _ReportArt(report),
  ),
  (
    title: 'Links people can read',
    text: 'Pick your own name for a link, or get a short code.',
    art: const _AliasArt(),
  ),
  (
    title: 'A QR code for every link',
    text: 'Show it on your phone, or save it as an image.',
    art: Center(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          border: Border.all(color: context.tone.line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: QrImageView(data: '$server', size: 124, padding: .zero),
      ),
    ),
  ),
  (
    title: 'Know which post worked',
    text: 'Tag a link for each place you share it, then compare them.',
    art: _TagsArt(report.breakdown[BreakdownKey.sources]!.take(4).toList()),
  ),
  (
    title: 'Ask your AI assistant',
    text: 'Connect Claude, Codex, Cursor and others to your links.',
    art: _ChatArt(report),
  ),
];

class _Slider extends StatefulWidget {
  const _Slider(this.slides);

  final List<_Slide> slides;

  @override
  State<_Slider> createState() => _SliderState();
}

class _SliderState extends State<_Slider> {
  final _pages = PageController();
  Timer? _timer;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _timer =
        MediaQuery.disableAnimationsOf(context) ||
            MediaQuery.accessibleNavigationOf(context)
        ? null
        : Timer.periodic(const Duration(seconds: 5), (_) => _next());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    // Nothing should move while someone types.
    if (View.of(context).viewInsets.bottom > 0) return;
    _show((_index + 1) % widget.slides.length);
  }

  void _show(int index) => MediaQuery.disableAnimationsOf(context)
      ? _pages.jumpToPage(index)
      : _pages.animateToPage(
          index,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // Room for a title and text of two lines each, at any text size.
    final words = scaler.scale(1) * (24 * (scaler.scale(1) > 1.2 ? 2 : 1) + 44);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // From the first touch on, the visitor turns the pages.
        Listener(
          onPointerDown: (_) => _timer?.cancel(),
          child: SizedBox(
            height: _artHeight + 20 + words * (scaler.scale(1) > 1.2 ? 1.4 : 1),
            child: PageView(
              controller: _pages,
              onPageChanged: (index) => setState(() => _index = index),
              children: [for (final slide in widget.slides) _slide(slide)],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, slide) in widget.slides.indexed)
              Semantics(
                button: true,
                selected: i == _index,
                label: slide.title,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    _timer?.cancel();
                    _show(i);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 12,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _index ? 28 : 16,
                      height: 4,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? context.tone.text
                            : context.tone.line2,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _slide(_Slide slide) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              // A picture: its words don't grow with the text size.
              child: MediaQuery.withNoTextScaling(
                child: Container(
                  height: _artHeight,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.tone.surface,
                    border: Border.all(color: context.tone.line),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: slide.art,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(slide.title, style: context.styles.sheet),
            ),
            const SizedBox(height: 2),
            Text(slide.text, style: context.styles.bodyMuted),
          ],
        ),
      ),
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: context.tone.positiveTint,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: context.tone.positive),
          const SizedBox(width: 4),
        ],
        Text(
          text,
          style: context.styles.label.copyWith(color: context.tone.positive),
        ),
      ],
    ),
  );
}

class _ReportArt extends StatelessWidget {
  const _ReportArt(this.report);

  final Report report;

  @override
  Widget build(BuildContext context) {
    final change = ((report.total / report.previous - 1) * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: Text('/s/$_code')),
            Text('Example', style: context.styles.tiny),
          ],
        ),
        const SizedBox(height: 8),
        Text('Clicks in 30 days', style: context.styles.small),
        Row(
          children: [
            Text(number(report.total), style: context.styles.title),
            const SizedBox(width: 9),
            _Tag('${change > 0 ? '+' : ''}$change%'),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => FittedBox(
              fit: BoxFit.fill,
              child: Spark(report.daily, width: box.maxWidth),
            ),
          ),
        ),
      ],
    );
  }
}

class _AliasArt extends StatelessWidget {
  const _AliasArt();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        'store.example/collections/summer?color=sand&size=m',
        style: context.styles.bodyMuted,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Icon(LucideIcons.arrowDown, size: 18, color: context.tone.text2),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 11, 11, 11),
        decoration: BoxDecoration(
          border: Border.all(color: context.tone.line2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                '/s/$_code',
                style: context.styles.sheet,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            const _Tag('Copied', icon: LucideIcons.check),
          ],
        ),
      ),
    ],
  );
}

class _TagsArt extends StatelessWidget {
  const _TagsArt(this.sources);

  final List<Count> sources;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final item in sources)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                FractionallySizedBox(
                  widthFactor: item.count / sources.first.count,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.tone.fill,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          nameFor(BreakdownKey.sources, item.name),
                          style: context.styles.body,
                        ),
                      ),
                      Text(
                        number(item.count),
                        style: context.styles.strong.inColumn,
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

class _ChatArt extends StatelessWidget {
  const _ChatArt(this.report);

  final Report report;

  @override
  Widget build(BuildContext context) {
    final daily = report.daily;
    final week = daily.skip(daily.length - 7).fold(0, (sum, n) => sum + n);
    final top = report.breakdown[BreakdownKey.referrers]!.first.name;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _bubble(context, 'How is $_code doing?', mine: true),
        const SizedBox(height: 10),
        _bubble(
          context,
          'It got ${number(week)} clicks in 7 days. Most people came from ${nameFor(BreakdownKey.referrers, top)}.',
        ),
      ],
    );
  }

  Widget _bubble(BuildContext context, String text, {bool mine = false}) =>
      FractionallySizedBox(
        widthFactor: 0.88,
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: mine ? context.tone.text : context.tone.fill,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(13),
                topRight: const Radius.circular(13),
                bottomLeft: Radius.circular(mine ? 13 : 4),
                bottomRight: Radius.circular(mine ? 4 : 13),
              ),
            ),
            child: Text(
              text,
              style: context.styles.body.copyWith(
                color: mine ? context.tone.surface : context.tone.text,
              ),
            ),
          ),
        ),
      );
}
