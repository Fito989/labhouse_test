import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../presentation/features/discover/cubit/stations_cubit.dart';
import '../../presentation/features/discover/view/discover_page.dart';
import '../../presentation/features/favorites/view/favorites_page.dart';
import '../../presentation/features/player/view/mini_player.dart';
import '../../presentation/features/player/view/now_playing_page.dart';
import '../../presentation/features/search/cubit/search_cubit.dart';
import '../../presentation/features/search/view/search_page.dart';
import '../../presentation/features/settings/view/settings_page.dart';
import '../../presentation/shared/widgets/floating_nav_bar.dart';
import '../di/injection.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScaffold()),
    GoRoute(
      path: '/now-playing',
      // Slides up from the bottom on open and back down on close.
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const NowPlayingPage(),
        // Non-opaque so the tabs stay visible behind it while it slides up or is
        // dragged back down — it reads as a sheet, not a separate page.
        opaque: false,
        transitionDuration: const Duration(milliseconds: 350),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    ),
  ],
);

/// Hosts the four tabs in a swipeable [PageView] with a persistent mini-player
/// and floating navigation bar. Pages keep their state (they all stay in the
/// tree) and can be reached by swiping or by tapping the nav.
class HomeScaffold extends StatefulWidget {
  const HomeScaffold({super.key});

  @override
  State<HomeScaffold> createState() => _HomeScaffoldState();
}

class _HomeScaffoldState extends State<HomeScaffold> {
  final PageController _controller = PageController();
  int _index = 0;

  late final List<Widget> _pages = [
    BlocProvider(
      create: (_) => sl<StationsCubit>()..load(),
      child: const DiscoverPage(),
    ),
    BlocProvider(
      create: (_) => sl<SearchCubit>()..loadFacets(),
      child: const SearchPage(),
    ),
    const FavoritesPage(),
    const SettingsPage(),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    // Animate only between adjacent tabs; jump for far taps so the PageView
    // doesn't scroll through (and briefly mount) the pages in between.
    if ((index - _index).abs() <= 1) {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _controller.jumpToPage(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _controller,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (index) => setState(() => _index = index),
        children: _pages,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          FloatingNavBar(
            currentIndex: _index,
            onTap: _goTo,
            items: [
              FloatingNavItem(icon: Symbols.explore, label: l10n.discoverTab),
              FloatingNavItem(icon: Symbols.search, label: l10n.searchTab),
              FloatingNavItem(icon: Symbols.favorite, label: l10n.favoritesTab),
              FloatingNavItem(icon: Symbols.settings, label: l10n.settingsTab),
            ],
          ),
        ],
      ),
    );
  }
}
