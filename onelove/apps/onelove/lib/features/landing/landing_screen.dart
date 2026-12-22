import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/app/router.dart';
import 'package:onelove/features/legal/legal_screen.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// What signed-out visitors see. The full marketing page is Phase 12.
class LandingScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDev = ref.watch(devRoutesProvider).isNotEmpty;
    return Scaffold(
      backgroundColor: OLColors.lime,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const OLLogo(OLLogoKind.wordmarkInk, height: 64),
                  const SizedBox(height: 48),
                  Text('Date the real person.', style: OLText.display(44, color: OLColors.ink)),
                  const SizedBox(height: 24),
                  const StickerTag('ONE MATCH AT A TIME', size: 18),
                  const SizedBox(height: 28),
                  Text(
                    'A free, video-first dating app. Every profile is recorded live, every person gets fair '
                    'reach, and you give one match your full attention.',
                    style: OLText.ui(19, color: OLColors.ink),
                  ),
                  const SizedBox(height: 36),
                  StickerButton(label: 'Continue with email', onPressed: () => context.push('/sign-in')),
                  const SizedBox(height: 16),
                  const LegalLinks(color: OLColors.ink),
                  if (isDev) ...[
                    const SizedBox(height: 32),
                    StickerButton(
                      label: 'Pick a test user',
                      color: OLColors.white,
                      onPressed: () => context.push('/dev/sign-in'),
                    ),
                    const SizedBox(height: 16),
                    StickerButton(
                      label: 'Widget gallery',
                      color: OLColors.white,
                      onPressed: () => context.push('/dev/gallery'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
