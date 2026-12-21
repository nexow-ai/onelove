import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Your active match, and how many people wait for the next slot.
class MatchScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premium = ref.watch(myProfileProvider).value?.hasPremium ?? false;
    final waiting = ref.watch(waitingLineProvider).value;
    final titles = Theme.of(context).textTheme;

    Future<void> refresh() =>
        Future.wait([ref.refresh(myMatchesProvider.future), ref.refresh(waitingLineProvider.future)]);

    return Scaffold(
      body: SafeArea(
        child: AsyncBody(
          value: ref.watch(myMatchesProvider),
          onRetry: refresh,
          builder: (matches) => RefreshIndicator(
            onRefresh: refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                Text(matches.length > 1 ? 'your matches' : 'your match', style: titles.displaySmall),
                const SizedBox(height: 16),
                if (matches.isEmpty)
                  const StickerBox(child: Text('Nobody yet. When someone you like likes you back, they show up here.')),
                for (final match in matches) ...[
                  _MatchCard(
                    match,
                    badge: MatchBadge(active: matches.length, slots: premium ? null : 1),
                  ),
                  const SizedBox(height: 20),
                ],
                if (waiting != null && waiting.total > 0) ...[
                  const SizedBox(height: 16),
                  Text('waiting for you', style: titles.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    '${waiting.total == 1 ? '1 person' : '${waiting.total} people'} liked you back. '
                    'They show up when you both have a free slot.',
                  ),
                  const SizedBox(height: 16),
                  _Blurs(waiting),
                ],
                if (!premium) ...[
                  const SizedBox(height: 28),
                  StickerBox(
                    color: OLColors.blue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text('Want more than one match?', style: OLText.ui(18, weight: 800, color: OLColors.white)),
                        const Text('Premium will let you chat with several people at once. Coming later.'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchCard extends ConsumerWidget {
  const new(this.match, {required this.badge});

  final ActiveMatch match;
  final Widget badge;

  Future<void> _end(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('End your match with ${match.displayName}?'),
        content: const Text('It ends for both of you, and you two won’t match again.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('End match')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await attempt(context, () => ref.read(apiProvider).endMatch(match.matchId));
    ref
      ..invalidate(myMatchesProvider)
      ..invalidate(waitingLineProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videos = match.matchedVideos;
    return Column(
      children: [
        StickerBox(
          color: OLColors.lime,
          child: Row(
            spacing: 16,
            children: [
              SizedBox(
                width: 72,
                height: 88,
                child: StickerBox(
                  radius: OLRadius.input,
                  shadow: Offset.zero,
                  padding: EdgeInsets.zero,
                  child: Poster(match.posterUrl),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${match.displayName}, ${match.age}', style: OLText.ui(20, weight: 800, color: OLColors.ink)),
                    Text('matched on ${videos == 1 ? '1 video' : '$videos videos'}'),
                  ],
                ),
              ),
              badge,
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => _end(context, ref),
          child: Text(
            'End this match',
            style: OLText.ui(
              15,
              weight: 800,
              color: Theme.of(context).colorScheme.onSurface,
            ).copyWith(decoration: TextDecoration.underline),
          ),
        ),
      ],
    );
  }
}

class _Blurs extends StatelessWidget {
  const new(this.waiting);

  final WaitingLine waiting;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 14,
      children: [
        for (final blur in waiting.blurs)
          SizedBox(
            width: 84,
            height: 112,
            child: StickerBox(
              color: OLColors.pink,
              radius: OLRadius.input,
              padding: EdgeInsets.zero,
              child: blur == null
                  ? const SizedBox.expand()
                  : Image.memory(
                      base64Decode(blur.split(',').last),
                      fit: BoxFit.cover,
                      width: 84,
                      height: 112,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
            ),
          ),
        if (waiting.total > waiting.blurs.length)
          Text('+${waiting.total - waiting.blurs.length}', style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }
}
