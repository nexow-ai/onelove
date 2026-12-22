import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/features/legal/legal_screen.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Signing up, one step at a time. The server says which step; leaving and coming back continues there.
class JoinScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        // A step that scrolled would leave the bar tinted for the next one.
        notificationPredicate: (_) => false,
        actions: [
          TextButton(
            onPressed: () => attempt(context, () => ref.read(apiProvider).signOut()),
            child: const Text('Sign out'),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncBody(
          // The previous step may be another person's.
          value: ref.watch(onboardingProvider).unwrapPrevious(),
          onRetry: () => ref.invalidate(onboardingProvider),
          builder: (step) => switch (step) {
            OnboardingStep.birthdate => const _Birthdate(),
            OnboardingStep.terms => const _Terms(),
            OnboardingStep.biometricMatching => const _BiometricMatching(),
            // Phase 3 puts the camera here.
            OnboardingStep.recording => const Message(
              title: 'Next: your video',
              text: 'You’ll record it live, right here. We’re still building this part.',
            ),
            OnboardingStep.tooYoung => const Message(
              title: 'OneLove is for adults',
              text: 'You have to be 18 to join. This account is locked, and we didn’t keep your birthdate.',
            ),
            OnboardingStep.suspended => const Message(
              title: 'This account is suspended',
              text: 'You can’t use OneLove with it right now.',
            ),
            // The router is already on its way to the feed.
            OnboardingStep.done => const SizedBox.shrink(),
          },
        ),
      ),
    );
  }
}

class _Birthdate extends ConsumerWidget {
  const new();

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 120),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.year,
      // Typing is off: 04/05 is April in one country and May in another.
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (date == null || !context.mounted) return;

    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('You’re ${ageToday(date)}?'),
        content: Text(
          'Born on ${MaterialLocalizations.of(context).formatFullDate(date)}. You can’t change this later.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Go back')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('That’s right')),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    await attempt(context, () => ref.read(onboardingProvider.notifier).setBirthdate(date));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FormPage(
      children: [
        Text('When were you born?', style: Theme.of(context).textTheme.displaySmall),
        const Text('People see your age, never your birthdate.'),
        StickerButton(label: 'Pick your birthdate', onPressed: () => _pick(context, ref)),
      ],
    );
  }
}

class _Terms extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_Terms> createState() => _TermsState();
}

class _TermsState extends ConsumerState<_Terms> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final terms = ref.watch(legalTextProvider(LegalText.terms));
    final privacy = ref.watch(legalTextProvider(LegalText.privacy));
    return AsyncBody(
      value: terms.hasValue ? privacy : terms,
      onRetry: () => ref
        ..invalidate(legalTextProvider(LegalText.terms))
        ..invalidate(legalTextProvider(LegalText.privacy)),
      builder: (_) => FormPage(
        children: [
          Text('Our side, and yours', style: Theme.of(context).textTheme.displaySmall),
          const Text(
            'The terms say what you can expect from OneLove and from each other. The privacy policy says what we do with your data.',
          ),
          const LegalLinks(),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _agreed,
            onChanged: (value) => setState(() => _agreed = value!),
            title: const Text('I agree to the terms, and I’ve read the privacy policy.'),
          ),
          StickerButton(
            label: 'Continue',
            onPressed: _agreed
                ? () => attempt(context, () async {
                    final onboarding = ref.read(onboardingProvider.notifier);
                    await onboarding.setConsent(terms.requireValue, granted: true);
                    await onboarding.setConsent(privacy.requireValue, granted: true);
                  })
                : null,
          ),
        ],
      ),
    );
  }
}

/// The face and voice question. Both answers look the same on purpose: neither is the right one.
class _BiometricMatching extends ConsumerWidget {
  const new({this.onDone});

  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = legalTextProvider(LegalText.biometricMatching);
    return AsyncBody(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      builder: (text) => FormPage(
        children: [
          Text('Match by face and voice?', style: Theme.of(context).textTheme.displaySmall),
          const Text('Your choice. You can change it in your profile whenever you like.'),
          LegalBody(text.body),
          for (final (label, granted) in const [('Turn on', true), ('Not now', false)])
            StickerButton(
              label: label,
              color: OLColors.white,
              onPressed: () => attempt(context, () async {
                await ref.read(onboardingProvider.notifier).setConsent(text, granted: granted);
                onDone?.call();
              }),
            ),
        ],
      ),
    );
  }
}

/// The same question, for turning it on later from the profile.
class BiometricMatchingScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(child: _BiometricMatching(onDone: () => Navigator.pop(context))),
  );
}
