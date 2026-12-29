import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_strings.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';

class BaristaAcademyApp extends ConsumerStatefulWidget {
  const BaristaAcademyApp({super.key, this.initialShowOnboarding = false});

  final bool initialShowOnboarding;

  @override
  ConsumerState<BaristaAcademyApp> createState() => _BaristaAcademyAppState();
}

class _BaristaAcademyAppState extends ConsumerState<BaristaAcademyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(showOnboarding: widget.initialShowOnboarding);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(settings.fontScale),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
