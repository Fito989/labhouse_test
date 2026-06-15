import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/theme_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTab)),
      body: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, theme) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.themeMode,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_rounded),
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_rounded),
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_rounded),
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {theme.mode},
              onSelectionChanged: (selection) =>
                  context.read<ThemeCubit>().setMode(selection.first),
            ),
            const Divider(height: 48),
            AboutListTile(
              icon: const Icon(Icons.info_outline_rounded),
              applicationName: l10n.appTitle,
              applicationVersion: '1.0.0',
              applicationLegalese:
                  '© 2026 Pol Bernal · Stations from Radio Browser',
              child: Text(l10n.about),
            ),
          ],
        ),
      ),
    );
  }
}
