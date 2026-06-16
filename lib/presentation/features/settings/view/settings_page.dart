import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_palettes.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/floating_nav_bar.dart';
import '../../player/cubit/player_cubit.dart';
import '../../player/cubit/player_state.dart';
import '../cubit/locale_cubit.dart';
import '../cubit/theme_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final playing = context.select<PlayerCubit, bool>(
      (c) => c.state is! PlayerStopped,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTab)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          homeBottomInset(context, playing: playing),
        ),
        children: [
          Text(l10n.appearance, style: text.titleLarge),
          const SizedBox(height: 14),
          const _BrightnessSelector(),
          const SizedBox(height: 24),
          Text(l10n.themeMode, style: text.titleMedium),
          const SizedBox(height: 14),
          const _ThemePicker(),
          const SizedBox(height: 32),
          Text(l10n.language, style: text.titleLarge),
          const SizedBox(height: 14),
          const _LanguageSelector(),
          const SizedBox(height: 32),
          const _AboutCard(),
        ],
      ),
    );
  }
}

class _BrightnessSelector extends StatelessWidget {
  const _BrightnessSelector();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mode = context.select<ThemeCubit, ThemeMode>((c) => c.state.mode);

    void select(ThemeMode m) {
      HapticFeedback.selectionClick();
      context.read<ThemeCubit>().setMode(m);
    }

    return Row(
      children: [
        Expanded(
          child: _SquareChoiceCard(
            icon: Symbols.brightness_auto,
            label: l10n.themeSystem,
            selected: mode == ThemeMode.system,
            scheme: scheme,
            onTap: () => select(ThemeMode.system),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SquareChoiceCard(
            icon: Symbols.light_mode,
            label: l10n.themeLight,
            selected: mode == ThemeMode.light,
            scheme: scheme,
            onTap: () => select(ThemeMode.light),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SquareChoiceCard(
            icon: Symbols.dark_mode,
            label: l10n.themeDark,
            selected: mode == ThemeMode.dark,
            scheme: scheme,
            onTap: () => select(ThemeMode.dark),
          ),
        ),
      ],
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context) {
    final selectedId = context.select<ThemeCubit, String>(
      (c) => c.state.palette.id,
    );
    final brightness = Theme.of(context).brightness;

    return _CardGrid(
      cards: [
        for (final palette in AppPalettes.all)
          Builder(
            builder: (context) {
              final preview = ColorScheme.fromSeed(
                seedColor: palette.seed,
                brightness: brightness,
              );
              return _ChoiceCard(
                leading: _gradientCircle(preview),
                label: palette.name,
                selected: palette.id == selectedId,
                scheme: preview,
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<ThemeCubit>().selectPalette(palette);
                },
              );
            },
          ),
      ],
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final current = Localizations.localeOf(context).languageCode;

    void select(Locale locale) {
      HapticFeedback.selectionClick();
      context.read<LocaleCubit>().setLocale(locale);
    }

    return _CardGrid(
      cards: [
        _ChoiceCard(
          leading: _textCircle('EN', scheme),
          label: 'English',
          selected: current == 'en',
          scheme: scheme,
          onTap: () => select(const Locale('en')),
        ),
        _ChoiceCard(
          leading: _textCircle('ES', scheme),
          label: 'Español',
          selected: current == 'es',
          scheme: scheme,
          onTap: () => select(const Locale('es')),
        ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        _showAboutDialog(context);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            _iconCircle(Symbols.info, scheme),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.about,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
            Icon(Symbols.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// Lays cards out two-per-row, matching width across selectors.
class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 16 * 2 - 12) / 2;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [for (final card in cards) SizedBox(width: width, child: card)],
    );
  }
}

/// Horizontal selectable card (theme + language pickers).
class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.leading,
    required this.label,
    required this.selected,
    required this.scheme,
    required this.onTap,
  });

  final Widget leading;
  final String label;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(scheme, selected),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
            AnimatedScale(
              duration: const Duration(milliseconds: 200),
              scale: selected ? 1 : 0,
              child: Icon(
                Symbols.check_circle,
                fill: 1,
                color: scheme.primary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact, square-ish selectable card (brightness picker, three in a row).
class _SquareChoiceCard extends StatelessWidget {
  const _SquareChoiceCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.scheme,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: _cardDecoration(scheme, selected),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? scheme.primary : scheme.primaryContainer,
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected ? scheme.onPrimary : scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration(ColorScheme scheme, bool selected) =>
    BoxDecoration(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: selected ? scheme.primary : scheme.outlineVariant,
        width: selected ? 2.5 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: scheme.shadow.withValues(alpha: 0.08),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );

Widget _gradientCircle(ColorScheme scheme) => Container(
  width: 34,
  height: 34,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    gradient: LinearGradient(colors: [scheme.primary, scheme.secondary]),
  ),
);

Widget _iconCircle(IconData icon, ColorScheme scheme) => Container(
  width: 34,
  height: 34,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: scheme.primaryContainer,
  ),
  child: Icon(icon, size: 18, color: scheme.onPrimaryContainer),
);

Widget _textCircle(String text, ColorScheme scheme) => Container(
  width: 34,
  height: 34,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: scheme.primaryContainer,
  ),
  child: Text(
    text,
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
      color: scheme.onPrimaryContainer,
    ),
  ),
);

/// A rounded, on-theme replacement for the stock `showAboutDialog`, fronted by
/// the app's ripple mark.
Future<void> _showAboutDialog(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final scheme = Theme.of(context).colorScheme;
  final text = Theme.of(context).textTheme;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _RippleMark(),
            const SizedBox(height: 18),
            Text(
              l10n.appTitle,
              style: text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'v1.0.0',
              style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.aboutTagline,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Text(
              '© 2026 Pol Bernal · Radio Browser',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      showLicensePage(
                        context: context,
                        applicationName: l10n.appTitle,
                        applicationVersion: 'v1.0.0',
                      );
                    },
                    child: Text(l10n.licenses),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(l10n.close),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// The app's ripple/"Resonance" mark: concentric rings on the theme gradient.
class _RippleMark extends StatelessWidget {
  const _RippleMark();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 78,
      height: 78,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.secondary],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: CustomPaint(painter: _RipplePainter(scheme.onPrimary)),
    );
  }
}

class _RipplePainter extends CustomPainter {
  const _RipplePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, 5.5, Paint()..color = color);
    canvas.drawCircle(
      c,
      13,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    canvas.drawCircle(
      c,
      21,
      Paint()
        ..color = color.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) => oldDelegate.color != color;
}
