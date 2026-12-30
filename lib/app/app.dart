import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/arthai_store.dart';
import 'router.dart';
import 'theme/arthai_theme.dart';

class ArthAIApp extends ConsumerWidget {
  const ArthAIApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(arthAIProvider.select((s) => s.themeMode));

    return MaterialApp.router(
      title: 'ArthAI — Personal Finance CFO',
      debugShowCheckedModeBanner: false,
      theme: ArthAITheme.light(),
      darkTheme: ArthAITheme.dark(),
      themeMode: themeMode,
      routerConfig: arthaiRouter,
    );
  }
}
