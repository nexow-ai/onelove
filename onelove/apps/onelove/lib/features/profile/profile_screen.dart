import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/features/legal/legal_screen.dart';
import 'package:onelove/features/onboarding/join_screen.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Your own details and videos. Views, likes and score are only ever shown here.
class ProfileScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AsyncBody(
                value: ref.watch(myProfileProvider),
                onRetry: () => ref.invalidate(myProfileProvider),
                builder: (me) => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  children: [
                    Text('${me.displayName}, ${me.age}', style: text.displaySmall),
                    const SizedBox(height: 8),
                    Text([?me.job, ?me.city].join(' · ')),
                    if (me.lookingFor case final lookingFor?) Text('Looking for: $lookingFor'),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (me.hasPremium) const StickerChip('PREMIUM', color: OLColors.blue),
                        for (final interest in me.interests) StickerChip(interest),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('your videos', style: text.titleLarge),
                    const SizedBox(height: 4),
                    const Text('Only you see these numbers.'),
                    const SizedBox(height: 16),
                    for (final video in ref.watch(myVideosProvider).value ?? const <MyVideo>[]) ...[
                      _VideoRow(video),
                      const SizedBox(height: 16),
                    ],
                    const SizedBox(height: 16),
                    const _BiometricSwitch(),
                    const LegalLinks(),
                  ],
                ),
              ),
            ),
            // Outside the profile, so that someone whose profile doesn't load can still leave.
            Padding(
              padding: const EdgeInsets.all(16),
              child: StickerButton(
                label: 'Sign out',
                color: OLColors.white,
                onPressed: () => attempt(context, () => ref.read(apiProvider).signOut()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Turning it off takes one tap. Turning it on shows first what it means.
class _BiometricSwitch extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('Face and voice matching', style: Theme.of(context).textTheme.titleMedium),
      subtitle: const Text('Lets us suggest people by how they look and sound.'),
      value: ref.watch(biometricMatchingProvider).value ?? false,
      onChanged: (on) => on
          ? Navigator.of(
              context,
              rootNavigator: true,
            ).push<void>(MaterialPageRoute(builder: (_) => const BiometricMatchingScreen()))
          : attempt(context, () async {
              final text = await ref.read(legalTextProvider(LegalText.biometricMatching).future);
              await ref.read(onboardingProvider.notifier).setConsent(text, granted: false);
            }),
    );
  }
}

class _VideoRow extends StatelessWidget {
  const new(this.video);

  final MyVideo video;

  @override
  Widget build(BuildContext context) {
    return StickerBox(
      child: Row(
        spacing: 16,
        children: [
          SizedBox(
            width: 60,
            height: 80,
            child: StickerBox(
              radius: OLRadius.input,
              shadow: Offset.zero,
              padding: EdgeInsets.zero,
              child: Poster(video.posterUrl),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${video.views} ${video.views == 1 ? 'view' : 'views'} · ${video.likes} ${video.likes == 1 ? 'like' : 'likes'}',
                  style: OLText.ui(16, weight: 800, color: OLColors.ink),
                ),
                if (video.score == null) const Text('Score shows once more people have watched.'),
              ],
            ),
          ),
          if (video.score case final score?)
            Semantics(
              label: 'Score $score out of 10',
              excludeSemantics: true,
              child: Text(score.toStringAsFixed(1), style: OLText.display(28, color: OLColors.ink)),
            ),
        ],
      ),
    );
  }
}
