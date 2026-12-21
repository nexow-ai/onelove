import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/features/likes/like_button.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Videos you liked. Someone you unlike stays until the tab is opened again, so a slip is one tap
/// to undo.
class LikesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: AsyncBody(
          value: ref.watch(likedVideosProvider),
          onRetry: () => ref.invalidate(likedVideosProvider),
          builder: (cards) => cards.isEmpty
              ? const Message(title: 'No likes yet.', text: 'Tap the heart on a video and it shows up here.')
              : RefreshIndicator(
                  onRefresh: () => ref.refresh(likedVideosProvider.future),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                        sliver: SliverToBoxAdapter(
                          child: Text('you liked', style: Theme.of(context).textTheme.displaySmall),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        sliver: SliverGrid.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 20,
                            childAspectRatio: 0.7,
                          ),
                          itemCount: cards.length,
                          itemBuilder: (_, index) => _LikedVideo(cards[index], key: ValueKey(cards[index].videoId)),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _LikedVideo extends StatelessWidget {
  const new(this.card, {super.key});

  final VideoCard card;

  @override
  Widget build(BuildContext context) {
    return StickerBox(
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Poster(card.posterUrl),
          Positioned(
            left: 12,
            right: 12,
            bottom: 14,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: StickerTag('${card.displayName}, ${card.age}', size: 15),
            ),
          ),
          Positioned(top: 8, right: 8, child: LikeButton(card, size: 44)),
        ],
      ),
    );
  }
}
