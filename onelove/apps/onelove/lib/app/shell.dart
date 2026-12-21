import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// The four tabs. On wide screens the app keeps a phone's width.
class Shell extends ConsumerWidget {
  const new(this.shell, {super.key});

  final StatefulNavigationShell shell;

  void _open(WidgetRef ref, int index) {
    // Other people change these lists too, so opening a tab refetches it. The old data stays visible
    // meanwhile. Live updates come with chat (Phase 7).
    switch (index) {
      case 1:
        ref.invalidate(likedVideosProvider);
      case 2:
        ref
          ..invalidate(myMatchesProvider)
          ..invalidate(waitingLineProvider);
      case 3:
        ref.invalidate(myVideosProvider);
    }
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const tabs = [
      ('Feed', Icons.play_arrow_rounded),
      ('Likes', Icons.favorite_rounded),
      ('Match', Icons.looks_one_rounded),
      ('Profile', Icons.person_rounded),
    ];
    return ColoredBox(
      color: OLColors.ink,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Scaffold(
            body: shell,
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(width: OLSticker.border, color: OLColors.ink),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    for (final (index, (label, icon)) in tabs.indexed)
                      Expanded(
                        child: _Tab(
                          label: label,
                          icon: icon,
                          selected: index == shell.currentIndex,
                          onTap: () => _open(ref, index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const new({required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? OLColors.ink : Theme.of(context).colorScheme.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? OLColors.lime : null,
              borderRadius: BorderRadius.circular(OLRadius.input),
              border: Border.all(width: 2, color: selected ? OLColors.ink : Colors.transparent),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 24),
                  Text(label, style: OLText.ui(12, weight: 800, color: color)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
