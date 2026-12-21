import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onelove/app/router.dart';
import 'package:onelove_ui/onelove_ui.dart';

class OneLoveApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'OneLove',
      debugShowCheckedModeBanner: false,
      theme: OLTheme.light,
      darkTheme: OLTheme.dark,
      // On the web, let a mouse drag the feed like a finger does.
      scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
