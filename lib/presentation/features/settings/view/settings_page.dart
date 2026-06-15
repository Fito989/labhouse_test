import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_palettes.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/theme_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTab)),
      body: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(l10n.themeMode, style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Pick a vibe — the whole app re-colors instantly.',
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            _PaletteGroup(
              label: l10n.themeDark,
              palettes: AppPalettes.dark,
              selectedId: state.palette.id,
            ),
            const SizedBox(height: 20),
            _PaletteGroup(
              label: l10n.themeLight,
              palettes: AppPalettes.light,
              selectedId: state.palette.id,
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

class _PaletteGroup extends StatelessWidget {
  const _PaletteGroup({
    required this.label,
    required this.palettes,
    required this.selectedId,
  });

  final String label;
  final List<AppPalette> palettes;
  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = (MediaQuery.sizeOf(context).width - 16 * 2 - 12) / 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final palette in palettes)
              SizedBox(
                width: width,
                child: _PaletteCard(
                  palette: palette,
                  selected: palette.id == selectedId,
                  onTap: () =>
                      context.read<ThemeCubit>().selectPalette(palette),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Preview the palette using its own derived scheme.
    final preview = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: palette.brightness,
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: preview.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? preview.primary : preview.outlineVariant,
            width: selected ? 2.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: preview.shadow.withValues(alpha: selected ? 0.4 : 0.2),
              blurRadius: selected ? 16 : 8,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [preview.primary, preview.secondary],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                palette.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: preview.onSurface,
                ),
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle_rounded,
                color: preview.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
