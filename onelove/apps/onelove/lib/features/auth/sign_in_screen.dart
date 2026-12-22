import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Signs in or up with a code sent by email. It never says whether an address has an account.
class SignInScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  static const _codeLength = 6;

  final _email = TextEditingController();
  final _code = TextEditingController();

  /// Where the last code went. Null while asking for the address.
  String? _sentTo;
  String? _error;
  bool _busy = false;

  /// Runs while the server would refuse to send another code.
  Timer? _wait;

  @override
  void dispose() {
    _wait?.cancel();
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) {
      return setState(() => _error = 'That doesn’t look like an email address.');
    }
    final sent = await _run(() => ref.read(apiProvider).sendCode(email));
    if (sent == null || !mounted) return;
    if (!sent) return setState(() => _error = 'We just sent a code. Wait a minute before asking for another.');
    _wait?.cancel();
    _wait = Timer(const Duration(minutes: 1), () => setState(() {}));
    _code.clear();
    setState(() => _sentTo = email);
  }

  Future<void> _verify() async {
    final right = await _run(() => ref.read(apiProvider).verifyCode(_sentTo!, _code.text));
    // When it is right, the router takes over.
    if (right == false && mounted) {
      _code.clear();
      setState(() => _error = 'That code didn’t work. Check the newest email, or ask for another code.');
    }
  }

  /// Null if it failed for a reason that trying again may solve.
  Future<bool?> _run(Future<bool> Function() action) async {
    if (_busy) return null;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await attempt(context, action);
    if (mounted) setState(() => _busy = false);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sentTo = _sentTo;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: FormPage(
          children: sentTo == null
              ? [
                  Text('What’s your email?', style: text.displaySmall),
                  const Text('We’ll send you a code. No password to remember.'),
                  TextField(
                    key: const ValueKey('email'),
                    controller: _email,
                    autofocus: true,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(labelText: 'Email', errorText: _error),
                  ),
                  StickerButton(label: 'Send me a code', onPressed: _busy ? null : _send),
                ]
              : [
                  Text('Check your email', style: text.displaySmall),
                  Text('We sent a code to $sentTo. It works for 10 minutes.'),
                  TextField(
                    key: const ValueKey('code'),
                    controller: _code,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(_codeLength),
                    ],
                    onChanged: (code) => code.length == _codeLength ? _verify() : null,
                    style: OLText.display(28, color: text.bodyLarge!.color).copyWith(letterSpacing: 6),
                    decoration: InputDecoration(labelText: '6-digit code', errorText: _error),
                  ),
                  StickerButton(
                    label: 'Send another code',
                    color: OLColors.white,
                    onPressed: _busy || (_wait?.isActive ?? false) ? null : _send,
                  ),
                  if (_wait?.isActive ?? false) const Text('You can ask for another one after a minute.'),
                  TextButton(
                    onPressed: () => setState(() => _sentTo = _error = null),
                    child: const Text('Use another email'),
                  ),
                ],
        ),
      ),
    );
  }
}
