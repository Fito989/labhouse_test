import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../l10n/generated/app_localizations.dart';
import '../presentation/features/settings/cubit/theme_cubit.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class WavelengthApp extends StatelessWidget {
  const WavelengthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, theme) => MaterialApp.router(
        title: 'Wavelength',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(theme.seed),
        darkTheme: AppTheme.dark(theme.seed),
        themeMode: theme.mode,
        themeAnimationDuration: const Duration(milliseconds: 450),
        routerConfig: appRouter,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}
