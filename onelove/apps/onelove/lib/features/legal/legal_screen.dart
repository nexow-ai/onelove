import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/models.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';

/// The terms, the privacy policy or the face and voice text. Open to everyone, signed in or not.
class LegalScreen extends ConsumerWidget {
  const new(this.kind, {super.key});

  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // Opened from a link there is nothing to go back to.
      appBar: AppBar(leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/'))),
      body: SafeArea(
        child: AsyncBody(
          value: ref.watch(legalTextProvider(kind)),
          onRetry: () => ref.invalidate(legalTextProvider(kind)),
          builder: (text) =>
              ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), children: [LegalBody(text.body)]),
        ),
      ),
    );
  }
}

/// Plain text in which lines that start with "# " are headings.
class LegalBody extends StatelessWidget {
  const new(this.body, {super.key});

  final String body;

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in body.split('\n'))
            if (line.startsWith('# '))
              Semantics(
                header: true,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Text(line.substring(2), style: Theme.of(context).textTheme.titleMedium),
                ),
              )
            else if (line.isNotEmpty)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(line)),
        ],
      ),
    );
  }
}

class LegalLinks extends StatelessWidget {
  const new({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = TextButton.styleFrom(
      foregroundColor: color ?? Theme.of(context).colorScheme.onSurface,
      padding: EdgeInsets.zero,
      textStyle: const TextStyle(decoration: TextDecoration.underline),
    );
    return Wrap(
      spacing: 20,
      children: [
        TextButton(
          style: style,
          onPressed: () => context.push('/legal/${LegalText.terms}'),
          child: const Text('Terms'),
        ),
        TextButton(
          style: style,
          onPressed: () => context.push('/legal/${LegalText.privacy}'),
          child: const Text('Privacy policy'),
        ),
      ],
    );
  }
}
