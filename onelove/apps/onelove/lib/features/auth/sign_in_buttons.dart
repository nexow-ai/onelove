import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/api.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Apple, Google and email, the same size: Apple asks that its button is never smaller than the others.
class SignInButtons extends ConsumerWidget {
  const new({super.key});

  static const _height = 52.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.watch(apiProvider);
    final providers = api.signInProviders;
    void signIn(SignInProvider provider) => attempt(context, () => api.signInWith(provider));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (providers.contains(SignInProvider.apple))
          SignInWithAppleButton(
            text: 'Continue with Apple',
            height: _height,
            borderRadius: BorderRadius.circular(_height),
            onPressed: () => signIn(SignInProvider.apple),
          ),
        if (providers.contains(SignInProvider.google)) _GoogleButton(onPressed: () => signIn(SignInProvider.google)),
        StickerButton(label: 'Continue with email', onPressed: () => context.push('/sign-in')),
      ],
    );
  }
}

/// Google's light button: white, grey outline, the four-colour G, Roboto Medium.
class _GoogleButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SignInButtons._height,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: OLColors.white,
          foregroundColor: const Color(0xFF1F1F1F),
          side: const BorderSide(color: Color(0xFF747775)),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontFamily: 'GoogleSignIn', fontSize: 17, fontWeight: FontWeight.w500),
        ),
        icon: SvgPicture.asset('assets/sign_in/google-g.svg', width: 20, height: 20, excludeFromSemantics: true),
        label: const Text('Continue with Google'),
      ),
    );
  }
}
