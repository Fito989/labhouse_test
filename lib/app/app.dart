import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../l10n/generated/app_localizations.dart';
import '../presentation/features/settings/cubit/locale_cubit.dart';
import '../presentation/features/settings/cubit/theme_cubit.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class WavelengthApp extends StatelessWidget {
  const WavelengthApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>().state;
    final locale = context.watch<LocaleCubit>().state;

    return MaterialApp.router(
      title: 'Wavelength',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(theme.seed, Brightness.light),
      darkTheme: AppTheme.build(theme.seed, Brightness.dark),
      themeMode: theme.mode,
      themeAnimationDuration: const Duration(milliseconds: 450),
      themeAnimationCurve: Curves.easeOutCubic,
      locale: locale,
      routerConfig: appRouter,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Tap anywhere outside a field to dismiss the keyboard/focus.
      builder: (context, child) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: child,
      ),
    );
  }
}
