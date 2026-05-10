import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

/// Root widget. Wraps the app in MaterialApp.router using the
/// Riverpod-managed [routerProvider].
class VastuSetuApp extends ConsumerWidget {
  const VastuSetuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'VastuSetu',
      debugShowCheckedModeBanner: false,
      theme: buildVsTheme(),
      routerConfig: router,
    );
  }
}
