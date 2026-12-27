import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class Wordmark extends StatelessWidget {
  const Wordmark({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: context.tone.text,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(LucideIcons.link2, size: 17, color: context.tone.surface),
      ),
      const SizedBox(width: 9),
      Text('Snip', style: context.styles.heading.copyWith(fontSize: 17)),
    ],
  );
}

/// The grey frame around a white sheet. On a phone the sheet fills the width;
/// on a tablet it sits in the middle.
class Frame extends StatelessWidget {
  const Frame({
    super.key,
    required this.leading,
    this.actions = const [],
    required this.child,
    this.bottom,
  });

  final Widget leading;
  final List<Widget> actions;
  final Widget child;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > sheetWidth + 40;
    return AnnotatedRegion(
      value: overlayStyle(context.tone),
      child: Scaffold(
        backgroundColor: context.tone.page,
        bottomNavigationBar: bottom,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wide ? sheetWidth : double.infinity,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(gutter, 4, 10, 6),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: controlHeight,
                      ),
                      // Bars keep their shape at large text sizes, as the
                      // system's own do.
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.3,
                        child: Row(
                          children: [leading, const Spacer(), ...actions],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(bottom: wide ? 16 : 0),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: context.tone.surface,
                        border: wide
                            ? Border.all(color: context.tone.line)
                            : Border(top: BorderSide(color: context.tone.line)),
                        borderRadius: wide ? BorderRadius.circular(14) : null,
                      ),
                      child: Material(
                        color: context.tone.surface,
                        child: child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A page that scrolls, and reloads when pulled down.
class ScrollPage extends StatelessWidget {
  const ScrollPage({super.key, this.onRefresh, required this.children});

  final Future<void> Function()? onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final list = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverList.list(children: children),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewPaddingOf(context).bottom,
          ),
        ),
      ],
    );
    if (onRefresh == null) return list;
    return RefreshIndicator(
      onRefresh: onRefresh!,
      color: context.tone.text,
      backgroundColor: context.tone.surface,
      child: list,
    );
  }
}
