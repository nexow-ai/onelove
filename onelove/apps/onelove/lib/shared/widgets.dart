import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// Shows loaded data. Data already on screen stays there during a refetch, even if it fails.
class AsyncBody<T> extends StatelessWidget {
  const new({required this.value, required this.onRetry, required this.builder, super.key});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncValue(hasValue: true, :final value) => builder(value as T),
      AsyncValue(hasError: true) => Message(
        title: 'That didn’t load.',
        text: 'Check your connection and try again.',
        action: StickerButton(label: 'Try again', color: OLColors.lime, onPressed: onRetry),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

/// A centred message, for empty and failed screens.
class Message extends StatelessWidget {
  const new({required this.title, required this.text, this.action, super.key});

  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(title, style: Theme.of(context).textTheme.displaySmall, textAlign: TextAlign.center),
            Text(text, textAlign: TextAlign.center),
            ?action,
          ],
        ),
      ),
    );
  }
}

/// A video's still image. Plain pink while it loads or if it can't.
class Poster extends StatelessWidget {
  const new(this.url, {super.key});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const empty = ColoredBox(color: OLColors.pink, child: SizedBox.expand());
    final url = this.url;
    if (url == null) return empty;
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      excludeFromSemantics: true,
      frameBuilder: (_, image, frame, _) => frame == null ? empty : image,
      errorBuilder: (_, _, _) => empty,
    );
  }
}

/// Runs something the user asked for and says so if it fails.
Future<T?> attempt<T>(BuildContext context, Future<T> Function() action) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    return await action();
  } on Object catch (error, stack) {
    FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stack, library: 'onelove'));
    messenger
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('That didn’t work. Try again.')));
    return null;
  }
}

/// A narrow, scrolling column for one question at a time.
class FormPage extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: children),
        ),
      ),
    );
  }
}
