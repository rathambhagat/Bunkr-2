import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'domain/providers/app_providers.dart';
import 'presentation/router/app_router.dart';

class BunkrApp extends ConsumerWidget {
  const BunkrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = ref.watch(accentColorProvider);
    return MaterialApp.router(
      title: 'Bunkr',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(accent),
      routerConfig: appRouter,
    );
  }
}
