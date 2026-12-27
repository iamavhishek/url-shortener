import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/account.dart';
import '../models/api_key.dart';
import '../state/session/session_bloc.dart';
import 'frame.dart';
import 'theme.dart';

const _tabs = [
  (label: 'Home', icon: LucideIcons.house, kind: null),
  (label: 'Links', icon: LucideIcons.link2, kind: null),
  (label: 'Activity', icon: LucideIcons.activity, kind: null),
  (label: 'API', icon: LucideIcons.codeXml, kind: KeyKind.api),
  (label: 'MCP', icon: LucideIcons.plug, kind: KeyKind.mcp),
];

/// The main pages and the bar that switches between them. What is turned off
/// in Settings leaves the bar.
class Shell extends StatelessWidget {
  const Shell({super.key, required this.pages});

  final StatefulNavigationShell pages;

  @override
  Widget build(BuildContext context) {
    final account = context.watch<SessionBloc>().state.account;
    return Frame(
      leading: const Wordmark(),
      actions: [if (account != null) _AccountButton(account)],
      bottom: Container(
        decoration: BoxDecoration(
          color: context.tone.page,
          border: Border(top: BorderSide(color: context.tone.line2)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: sheetWidth),
              child: Row(
                children: [
                  for (final (index, tab) in _tabs.indexed)
                    if (tab.kind == null || (account?.has(tab.kind!) ?? true))
                      Expanded(
                        child: _Tab(
                          label: tab.label,
                          icon: tab.icon,
                          selected: index == pages.currentIndex,
                          onTap: () => pages.goBranch(
                            index,
                            // A second tap goes back to the start of the page.
                            initialLocation: index == pages.currentIndex,
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
      child: pages,
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.tone.text : context.tone.text2;
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 9, bottom: 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: context.styles.tiny.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                // Five labels have to share the width at any text size.
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.2),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountButton extends StatelessWidget {
  const _AccountButton(this.account);

  final Account account;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Settings',
    onPressed: () => context.push('/settings'),
    icon: Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.tone.surface,
        shape: BoxShape.circle,
        border: Border.all(color: context.tone.line2),
      ),
      child: Text(
        '${account.name}${account.email}'.characters.first.toUpperCase(),
        style: context.styles.label,
        textScaler: TextScaler.noScaling,
      ),
    ),
  );
}
