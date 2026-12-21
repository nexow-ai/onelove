import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// "It's a match", right after the like that started it.
class MatchedScreen extends ConsumerWidget {
  const new({required this.matchId, super.key});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final match = ref.watch(myMatchesProvider).value?.where((match) => match.matchId == matchId).firstOrNull;
    return Scaffold(
      backgroundColor: OLColors.pink,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const OLLogo(OLLogoKind.match, height: 150),
                const SizedBox(height: 32),
                Text(
                  'It’s a match.',
                  style: OLText.display(38, color: OLColors.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Keeps its height while the name loads.
                SizedBox(
                  height: 52,
                  child: match == null ? null : StickerTag('${match.displayName}, ${match.age}', size: 22),
                ),
                const SizedBox(height: 20),
                Text(
                  'You liked each other’s videos.',
                  style: OLText.ui(18, color: OLColors.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                StickerButton(label: 'See your match', color: OLColors.lime, onPressed: () => context.go('/match')),
                const SizedBox(height: 16),
                StickerButton(
                  label: 'Keep watching',
                  color: OLColors.white,
                  onPressed: () => context.canPop() ? context.pop() : context.go('/feed'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
