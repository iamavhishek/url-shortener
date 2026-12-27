import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Moves a soft light over the grey shapes inside it while something loads.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (box) => LinearGradient(
            begin: Alignment(-3 + 4 * _controller.value, 0),
            end: Alignment(-1 + 4 * _controller.value, 0),
            colors: [
              context.tone.shimmer.withValues(alpha: 0),
              context.tone.shimmer,
              context.tone.shimmer.withValues(alpha: 0),
            ],
          ).createShader(box),
          child: child,
        ),
      ),
    ),
  );
}

class Bone extends StatelessWidget {
  const Bone({super.key, this.width, this.height = 12, this.radius = 4});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.tone.line,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// The outline of a list of links or clicks.
class BoneRows extends StatelessWidget {
  const BoneRows({super.key, this.count = 6, this.lines = true});

  final int count;

  /// Hairlines between the rows.
  final bool lines;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < count; i++)
        Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: gutter),
          decoration: BoxDecoration(
            border: lines
                ? Border(bottom: BorderSide(color: context.tone.line))
                : null,
          ),
          child: Row(
            children: [
              const Bone(width: 38, height: 38, radius: controlRadius),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Bone(width: const [150.0, 116.0, 172.0, 134.0][i % 4]),
                    const SizedBox(height: 9),
                    Bone(
                      width: const [104.0, 140.0, 92.0, 122.0][i % 4],
                      height: 10,
                    ),
                  ],
                ),
              ),
              const Bone(width: 48),
            ],
          ),
        ),
    ],
  );
}

/// The outline of a report.
class BoneReport extends StatelessWidget {
  const BoneReport({super.key});

  @override
  Widget build(BuildContext context) => Shimmer(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(width: 130),
              SizedBox(height: 14),
              Bone(width: 110, height: 38, radius: 7),
              SizedBox(height: 22),
              Bone(width: 150, height: controlHeight, radius: controlRadius),
              SizedBox(height: 22),
              Bone(height: 170, radius: controlRadius),
            ],
          ),
        ),
        Divider(height: 1, color: context.tone.line),
        const BoneRows(count: 4),
      ],
    ),
  );
}
