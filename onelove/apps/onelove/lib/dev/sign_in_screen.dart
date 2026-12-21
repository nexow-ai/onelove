import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/shared/providers.dart';
import 'package:onelove/shared/widgets.dart';
import 'package:onelove_ui/onelove_ui.dart';

/// The people worth trying in backend/supabase/seed.sql. They only exist in the local database.
const _people = [
  ('Marc', 'Free, no match yet. Laia, Noa and Emma already like him.'),
  ('Laia', 'Free, no match yet. Likes Marc.'),
  ('Pol', 'Free, matched with Carla. Three people wait for him.'),
  ('Carla', 'Free, matched with Pol. Nobody waits.'),
  ('Júlia', 'Premium, two active matches.'),
  ('Àlex', 'Free, looking for everyone. Brand new.'),
];

class DevSignInScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test users')),
      body: ListView(
        children: [
          for (final (index, (name, story)) in _people.indexed)
            ListTile(
              title: Text(name, style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text(story),
              trailing: const Icon(Icons.arrow_forward_rounded, color: OLColors.pink),
              onTap: () =>
                  attempt(context, () => ref.read(apiProvider).signIn('user${index + 1}@onelove.test', 'onelove-dev')),
            ),
        ],
      ),
    );
  }
}
