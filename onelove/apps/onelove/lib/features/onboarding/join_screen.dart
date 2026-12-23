import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/features/legal/legal_screen.dart';
import 'package:onelove/features/recording/record_screen.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';
import 'package:video_player/video_player.dart';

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
            OnboardingStep.recording => const _Recording(),
            OnboardingStep.processing => const _Processing(),
            // Phase 4 puts the profile here.
            OnboardingStep.profile => const Message(
              title: 'Your video is approved',
              text: 'Next: your profile. We’re still building this part.',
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

class _Recording extends ConsumerWidget {
  const new();

  /// Why the last video was turned down, by `videos.reject_reason`.
  static const _why = {
    'liveness': 'We didn’t hear both words. Record again and say them clearly.',
    'too_short': 'It was shorter than 20 seconds. Record one a bit longer.',
    'too_long': 'It was longer than 2 minutes. Record a shorter one.',
    'unreadable': 'We couldn’t open the file. Please record it again.',
    'expired': 'It wasn’t sent in time. Record a new one.',
    'failed': 'Something went wrong on our side. Please record it again.',
    'review': 'Our team couldn’t approve it. Record a new one: just you, clearly visible, talking about yourself.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(recordsHereProvider)) {
      return const Message(
        title: 'Record your video in the app',
        text: 'Videos are recorded live on a phone. Open OneLove on yours and sign in with the same email.',
      );
    }
    final last = ref.watch(myVideosProvider).value?.firstOrNull;
    final why = last?.status == 'rejected' ? _why[last?.rejectReason] : null;
    return FormPage(
      children: [
        Text(why == null ? 'Next: your video' : 'Record a new video', style: Theme.of(context).textTheme.displaySmall),
        if (why != null) Text(why),
        const Text(
          'Talk about yourself for 20 seconds to 2 minutes. Find good light and look at the camera. '
          'We’ll show you two words to say: they show it’s really you, right now.',
        ),
        StickerButton(
          label: why == null ? 'Record' : 'Record again',
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const RecordScreen())),
        ),
      ],
    );
  }
}

/// Waits for the checks and a person from the team. Asks again every 15 s and when the app comes back.
class _Processing extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_Processing> createState() => _ProcessingState();
}

class _ProcessingState extends ConsumerState<_Processing> {
  late final Timer _poll;
  late final AppLifecycleListener _resume;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => _refresh());
    _resume = AppLifecycleListener(onResume: _refresh);
  }

  void _refresh() {
    ref.invalidate(myVideosProvider);
    ref.read(onboardingProvider.notifier).refresh().ignore();
  }

  @override
  void dispose() {
    _poll.cancel();
    _resume.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = ref.watch(myVideosProvider).value?.firstOrNull?.videoUrl;
    return FormPage(
      children: [
        Text('We’re checking your video', style: Theme.of(context).textTheme.displaySmall),
        const Text(
          'Someone from our team watches every new video before it goes live. You can close the app meanwhile.',
        ),
        if (url == null)
          const Text('It’s being prepared. You can watch it here in a minute.')
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: _Watch(url, key: ValueKey(url)),
          ),
      ],
    );
  }
}

/// Your own video, as others will see it.
class _Watch extends StatefulWidget {
  const new(this.url, {super.key});

  final String url;

  @override
  State<_Watch> createState() => _WatchState();
}

class _WatchState extends State<_Watch> {
  late final _player = VideoPlayerController.networkUrl(Uri.parse(widget.url));

  @override
  void initState() {
    super.initState();
    unawaited(_player.initialize().then((_) => _player.setLooping(true)).then((_) => mounted ? setState(() {}) : null));
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _player.value.isInitialized ? Center(child: Playback(_player)) : const Poster(null);
}
