import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/link.dart';
import '../state/links/links_bloc.dart';
import '../state/links/links_state.dart';
import 'home_page.dart';
import 'kit/button.dart';
import 'kit/empty.dart';
import 'kit/field.dart';
import 'kit/notice.dart';
import 'kit/section.dart';
import 'kit/select.dart';
import 'kit/skeleton.dart';
import 'links/link_tile.dart';
import 'links/shortener.dart';
import 'theme.dart';

class LinksPage extends StatefulWidget {
  const LinksPage({super.key, required this.creating});

  /// The form for a new link is open above the list.
  final bool creating;

  @override
  State<LinksPage> createState() => _LinksPageState();
}

class _LinksPageState extends State<LinksPage> {
  final _search = TextEditingController();
  bool _byClicks = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<LinksBloc, LinksState>(
    builder: (context, state) {
      final links = state.links;
      final creating = widget.creating && !state.demo;
      final words = _search.text.trim().toLowerCase();
      final shown = [
        ...?links?.where(
          (link) => '${link.code} ${link.url}'.toLowerCase().contains(words),
        ),
      ];
      if (_byClicks) shown.sort((a, b) => b.clicks.compareTo(a.clicks));
      return RefreshIndicator(
        onRefresh: context.read<LinksBloc>().reload,
        color: context.tone.text,
        backgroundColor: context.tone.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: PageHead(
                title: 'Links',
                text: 'Every link you’ve saved, with its clicks.',
                sample: state.demo,
                action: state.demo
                    ? const ExitDemo()
                    : creating
                    ? SnipIconButton(
                        LucideIcons.x,
                        label: 'Close the form',
                        bordered: true,
                        onPressed: () => context.go('/links'),
                      )
                    : const NewLinkButton(),
              ),
            ),
            if (creating)
              const SliverToBoxAdapter(
                child: Section(
                  title: 'Shorten a link',
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 22),
                    child: Shortener(autofocus: true),
                  ),
                ),
              ),
            if (state.error != null)
              SliverToBoxAdapter(
                child: ErrorText(
                  state.error!,
                  padding: const EdgeInsets.fromLTRB(gutter, 16, gutter, 0),
                ),
              ),
            if (links == null)
              SliverToBoxAdapter(
                child: state.error == null
                    ? const Shimmer(child: BoneRows())
                    : const SizedBox(),
              )
            else if (links.isEmpty)
              SliverToBoxAdapter(
                child: Empty(
                  icon: LucideIcons.link2,
                  title: 'No links yet',
                  text: 'Links you create are saved here with their clicks.',
                  action: creating
                      ? null
                      : SnipButton(
                          'Create your first link',
                          kind: ButtonKind.primary,
                          onPressed: () => context.go('/links?new=1'),
                        ),
                ),
              )
            else ...[
              SliverToBoxAdapter(child: _tools(shown.length, links)),
              if (shown.isEmpty)
                SliverToBoxAdapter(
                  child: Empty(
                    icon: LucideIcons.search,
                    title: 'No matching links',
                    text: 'Search looks at short links and where they lead.',
                    outline: false,
                    action: SnipButton(
                      'Clear search',
                      onPressed: () => setState(_search.clear),
                    ),
                  ),
                ),
              SliverList.builder(
                itemCount: shown.length,
                itemBuilder: (context, i) => LinkTile(
                  key: ValueKey(shown[i].code),
                  link: shown[i],
                  onTap: () => context.push('/link/${shown[i].code}'),
                ),
              ),
            ],
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        ),
      );
    },
  );

  Widget _tools(int count, List<Link> links) => Container(
    padding: const EdgeInsets.fromLTRB(gutter, 16, gutter, 14),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.tone.line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SnipField(
          icon: LucideIcons.search,
          placeholder: 'Search links',
          semanticLabel: 'Search links',
          controller: _search,
          literal: true,
          action: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          end: _search.text.isEmpty
              ? null
              : SnipIconButton(
                  LucideIcons.x,
                  label: 'Clear search',
                  onPressed: () => setState(_search.clear),
                ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            SnipSelect(
              label: 'Sort links',
              value: _byClicks,
              options: const [
                (value: false, label: 'Newest first'),
                (value: true, label: 'Most clicks'),
              ],
              onChanged: (value) => setState(() => _byClicks = value),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _search.text.trim().isEmpty
                    ? '${links.length} ${links.length == 1 ? 'link' : 'links'}'
                    : '$count of ${links.length} links',
                style: context.styles.small,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
