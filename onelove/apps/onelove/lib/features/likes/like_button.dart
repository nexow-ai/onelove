import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Likes or unlikes a video, and opens the "It's a match" screen when that starts a match.
class LikeButton extends ConsumerWidget {
  const new(this.card, {this.size = 84, super.key});

  final VideoCard card;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HeartLikeButton(
      liked: ref.watch(isLikedProvider(card)),
      size: size,
      onPressed: () async {
        final match = await attempt(context, () => ref.read(likeChangesProvider.notifier).toggle(card));
        if (match != null && context.mounted) await context.push('/matched/$match');
      },
    );
  }
}
